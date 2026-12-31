"""Hourly weather (ERA5) and the rain forecasts that were issued one and two days ahead, from Open-Meteo."""
import json, time, urllib.parse, urllib.request
SITES = {'Alexandria': (31.2, 29.9), 'Valencia': (39.47, -0.38), 'Bologna': (44.5, 11.34), 'Toulouse': (43.6, 1.44)}


def get(url, q):
    for k in range(5):
        try: return json.load(urllib.request.urlopen(url + urllib.parse.urlencode(q, safe=','), timeout=90))['hourly']
        except Exception as e: print(e, getattr(e, 'read', lambda: b'')()[:200]); time.sleep(12)
    raise SystemExit('Open-Meteo did not answer')


for name, (a, b) in SITES.items():
    rows = []
    for y in (2024, 2025):
        q = dict(latitude=a, longitude=b, start_date=f'{y}-04-01', end_date=f'{y}-09-30', timezone='UTC')
        w = get('https://archive-api.open-meteo.com/v1/archive?', dict(q, wind_speed_unit='ms', hourly='temperature_2m,relative_humidity_2m,wind_speed_10m,shortwave_radiation,surface_pressure,precipitation,et0_fao_evapotranspiration'))
        f = get('https://previous-runs-api.open-meteo.com/v1/forecast?', dict(q, hourly='precipitation_previous_day1,precipitation_previous_day2'))
        k = [c for c in w if c != 'time']; g = [c for c in f if c != 'time']
        rows += [[t] + [w[c][i] for c in k] + [f[c][i] for c in g] for i, t in enumerate(w['time'])]
        print(name, y, len(w['time']), 'missing forecasts', [sum(x is None for x in f[c]) for c in g], 'rain %.0f mm' % sum(w['precipitation']), 'forecast %.0f' % sum(x or 0 for x in f[g[0]])); time.sleep(2)
    with open(f'data/{name}.csv', 'w', newline='\n') as o:
        o.write('time,T,RH,wind10,solar,pressure,rain,ET0_reference,rain_forecast_24h,rain_forecast_48h\n' + ''.join(','.join('' if x is None else str(x) for x in r) + '\n' for r in rows))
