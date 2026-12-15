"""The standard change table, built from any processed file in the shared layout.

Usage: python analysis/change_table.py us_mtf   (writes outputs/us_mtf/change_table.csv)
All rules are in analysis/settings.yaml.
"""
import os, sys
import pandas as pd, yaml
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
import config

def yrs(a, b):
    return f"{a}" if a == b else f"{a}-{str(b)[2:] if str(a)[:2] == str(b)[:2] and b - a < 10 else b}"

def table(source, settings=None, data=None):
    S = settings or yaml.safe_load(open(os.path.join(config.ROOT, 'analysis', 'settings.yaml')))[source]
    d = data if data is not None else pd.read_csv(os.path.join(config.PROCESSED, f'{source}.csv'))
    d = d[d.age_group == S['age_group']]
    b0, b1 = S['baseline']; bl = yrs(b0, b1); dec = S['decimals']; last = S['last_year']
    rows = []
    for oid in S['order']:
        for sx, sxl in (('F', 'Girls'), ('M', 'Boys')):
            s = d[(d.outcome_id == oid) & (d.sex == sx)].set_index('year').value.sort_index()
            worse = -1 if oid in S['better_when_higher'] else 1
            base = s.loc[b0:b1].mean(); y19 = s[2019]; end = s[last]
            rec = s.loc[S['peak_from']:]
            pk = int(rec.idxmax() if worse > 0 else rec.idxmin())
            improved = pk != last and (end - s[pk]) * worse < 0 and abs(end / s[pk] - 1) > S['improvement_margin']
            if improved:
                pre = s.loc[S['closest_from']:pk - 1]; closest = int((pre - end).abs().idxmin())
                ref = s[pk]; started = f"Yes, {'peaked' if worse > 0 else 'troughed'} in {pk}"
            else:
                closest = '--'; ref = s[S['no_improvement_ref']]; started = 'No'
            row = {'outcome_id': oid, 'Sex': sxl, 'Improvements started? When?': started,
                   f'Earlier year with the closest rate to {last}': closest,
                   f'% change {bl} to 2019': f"{(y19 / base - 1) * 100:+.1f}%",
                   f'% change peak to {last}': f"{(end / ref - 1) * 100:+.1f}%",
                   f'Abs change {bl} to 2019': f"{y19 - base:+.1f}pp",
                   f'Abs change peak to {last}': f"{end - ref:+.1f}pp",
                   f'% change {bl} to {last}': f"{(end / base - 1) * 100:+.{S['total_change_decimals']}f}%",
                   bl: f"{base:.{dec}f}"}
            for lab, (a, b) in S['levels'].items():
                row[lab] = f"{s.loc[a:b].mean():.{dec}f}"
            rows.append(row)
    return pd.DataFrame(rows)

if __name__ == '__main__':
    src = sys.argv[1]
    t = table(src)
    os.makedirs(os.path.join(config.OUTPUTS, src), exist_ok=True)
    t.to_csv(os.path.join(config.OUTPUTS, src, 'change_table.csv'), index=False)
    pd.set_option('display.width', 300); print(t.to_string(index=False))
