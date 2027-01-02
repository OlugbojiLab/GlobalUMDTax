"""Build LiuShearerStationMatches.csv: this study's contiguous-US negative-polarity picks, matched to the
negative-polarity S reflectors of Liu & Shearer (2021).

For each of our stations inside their two regions, take their nearest 1-degree grid node for each horizon
(shallow MLD, deep MLD, LAB) and, of those reflectors, the one closest in depth to ours.

Inputs
  ../../Data/LiuShearer/Liu_{shallow_MLD,deep_MLD,LAB}.txt   their picked depths on a 1-degree grid (lat, lon, depth)
  ../../Data/LiuShearer/{WesternUS,CentralEasternUS}.xy      their two region outlines (lon lat)
  ../../Data/MachineLearningData/rf_global_clustering/results/clustered_data_Neg_CAM22.csv   our picks and classes
  ../../Data/MachineLearningData/rf_global_clustering/data/Data_Global_R1Meta.csv            our station coordinates
Output
  ../../Data/LiuShearer/LiuShearerStationMatches.csv         the table LiuShearerComparison.m reads

Classes are the CAM-22 GMM k = 4 labels, numbered as in Figure 2: C1 = 2, C2 = 3, C3 = 0, C4 = 1.
Run from this folder:  python BuildLiuShearerStationMatches.py   (about 1 s)
"""
import csv
import math
import os
import statistics as st

H = os.path.dirname(os.path.abspath(__file__))
D = os.path.normpath(os.path.join(H, '..', '..', 'Data'))
CL = os.path.join(D, 'MachineLearningData', 'rf_global_clustering', 'results', 'clustered_data_Neg_CAM22.csv')
ME = os.path.join(D, 'MachineLearningData', 'rf_global_clustering', 'data', 'Data_Global_R1Meta.csv')
LI = os.path.join(D, 'LiuShearer')
RMAX = 1.0                                   # degrees: one Liu grid cell
ML2C = {2: 'C1', 3: 'C2', 0: 'C3', 1: 'C4'}


def read_liu(fn):
    pts = []
    with open(os.path.join(LI, fn)) as f:
        for ln in f:
            v = ln.replace('\t', ' ').split()
            try:
                la, lo, z = map(float, v[:3])
            except ValueError:
                continue                    # header
            if not math.isnan(z):
                pts.append((la, lo, z))
    return pts


def poly(fn):
    with open(os.path.join(LI, fn)) as f:
        return [tuple(map(float, l.split()[:2])) for l in f if l.strip()]


def inside(lo, la, P):
    c = False
    for i in range(len(P)):
        x1, y1 = P[i]
        x2, y2 = P[(i + 1) % len(P)]
        if (y1 > la) != (y2 > la) and lo < x1 + (la - y1) * (x2 - x1) / (y2 - y1):
            c = not c
    return c


def gc(la1, lo1, la2, lo2):
    p1, p2 = math.radians(la1), math.radians(la2)
    dl = math.radians(lo2 - lo1)
    return math.degrees(math.acos(max(-1, min(1, math.sin(p1) * math.sin(p2) + math.cos(p1) * math.cos(p2) * math.cos(dl)))))


L = {'shallow MLD': read_liu('Liu_shallow_MLD.txt'), 'deep MLD': read_liu('Liu_deep_MLD.txt'), 'LAB': read_liu('Liu_LAB.txt')}
W, E = poly('WesternUS.xy'), poly('CentralEasternUS.xy')
coord = {r['StationName']: (float(r['Latitude']), float(r['Longitude'])) for r in csv.DictReader(open(ME))}

rows = []
for r in csv.DictReader(open(CL)):
    s = r['StationName']
    if s not in coord:
        continue
    la, lo = coord[s]
    reg = 'WUS' if inside(lo, la, W) else ('CEUS' if inside(lo, la, E) else None)
    if reg is None:
        continue
    z = float(r['Neg_Depth'])
    c = ML2C[int(float(r['GMM_k4']))]
    m = {}
    for k, pts in L.items():
        best = min(((gc(la, lo, a, b), d) for a, b, d in pts), default=(99, None))
        m[k] = best[1] if best[0] <= RMAX else None
    cand = [(abs(z - d), k, d) for k, d in m.items() if d is not None]
    near = min(cand) if cand else None
    rows.append(dict(station=s, lat=la, lon=lo, region=reg, cls=c, z=z, **{k: m[k] for k in L},
                     nearest=near[1] if near else '', dz=(z - near[2]) if near else None))


def P(*a):
    print(*a)


P('This study vs Liu & Shearer (2021) negative-polarity S reflectors, contiguous US')
P('Liu picks: ' + ', '.join(f'{k} {len(v)} nodes (median {st.median([p[2] for p in v]):.0f} km, '
                            f'{min(p[2] for p in v):.0f}-{max(p[2] for p in v):.0f})' for k, v in L.items()))
for reg in ('WUS', 'CEUS', 'all'):
    R = [r for r in rows if reg == 'all' or r['region'] == reg]
    M = [r for r in R if r['dz'] is not None]
    if not R:
        continue
    ad = [abs(r['dz']) for r in M]
    P(f'\n{reg}: {len(R)} stations; {len(M)} with a Liu reflector within {RMAX:.0f} deg')
    if M:
        P(f'  nearest-in-depth Liu reflector: median |dz| {st.median(ad):.1f} km; within 10 km {sum(a <= 10 for a in ad)}'
          f' ({100*sum(a <= 10 for a in ad)/len(M):.0f}%), within 20 km {sum(a <= 20 for a in ad)}'
          f' ({100*sum(a <= 20 for a in ad)/len(M):.0f}%); median dz (ours - Liu) {st.median([r["dz"] for r in M]):+.1f} km')
        for k in L:
            K = [r for r in M if r['nearest'] == k]
            if K:
                P(f'    matched to Liu {k:11s}: {len(K):3d}  our depth median {st.median([r["z"] for r in K]):.0f} km,'
                  f' Liu {st.median([r[k] for r in K]):.0f} km, median dz {st.median([r["dz"] for r in K]):+.1f}')
    for c in ('C1', 'C2', 'C3', 'C4'):
        C = [r for r in M if r['cls'] == c]
        n = sum(r['cls'] == c for r in R)
        if n:
            a = [abs(r['dz']) for r in C]
            P(f'  {c}: {n:3d} stations, {len(C):3d} matched' + (f'; median |dz| {st.median(a):.1f} km, within 20 km '
              f'{sum(x <= 20 for x in a)}/{len(C)}; our median depth {st.median([r["z"] for r in C]):.0f} km' if C else ''))

with open(os.path.join(LI, 'LiuShearerStationMatches.csv'), 'w', newline='') as f:
    w = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
    w.writeheader()
    w.writerows(rows)
