# Smart watering system

A soil sensor node that decides when a tomato field needs water, using its own readings, the weather and rain forecasts. It includes a simulated soil sensor, controller code in C for a small microcontroller, and a local cloud dashboard. Built in MATLAB and Simulink (R2019b), all in software. Based on [MathWorks challenge project 219](https://github.com/mathworks/MATLAB-Simulink-Challenge-Project-Hub/tree/main/projects/Smart%20Watering%20System%20with%20Internet%20of%20Things).

## Main results

Irrigation per season in mm, average of 2024 and 2025. Yield loss from dry soil is in brackets.

| Place | Timer | Soil sensor only | Sensor and weather | With rain forecast |
|---|---|---|---|---|
| Alexandria | 923 (5.5%) | 932 (0.5%) | 835 (1.6%) | 834 (1.6%) |
| Valencia | 923 (0.4%) | 820 (0.3%) | 706 (0.9%) | 704 (0.9%) |
| Bologna | 923 (0.1%) | 585 (0.2%) | 495 (0.3%) | 488 (0.4%) |
| Toulouse | 923 (0.0%) | 494 (0.2%) | 412 (0.2%) | 410 (0.3%) |

- **Adding weather to the soil sensor saves 10-17% more water** than the sensor alone, for up to 1.1 points more yield loss.
- **The rain forecast adds almost nothing, 0-2%.** Drip irrigation here refills the soil every few days, so a missed rain costs little. A node without internet does nearly as well.
- **A timer fails both ways.** It wastes about half its water in Toulouse, and still leaves the crop dry in Alexandria's hottest weeks.

![Strategies](results/strategies.png)
![Season](results/season.png)

The forecasts are the ones really issued one and two days ahead, not the rain that later fell.

## The soil sensor

A time-domain reflectometry probe sends a fast pulse down two rods and times the echo, which slows down in wet soil.

![Sensor](results/sensor.png)

The simulated probe reads water content within 0.014, at any salt level from 0.5 to 4 dS/m. A cheap resistive probe calibrated at 1 dS/m is off by about 0.13 when the salt doubles, which makes it useless with fertiliser or salty water.

## How it works

1. `tdr_trace.m` simulates the echo and `tdr_moisture.m` turns it into water content.
2. `reference_et.m` computes evaporation from weather with the FAO-56 Penman-Monteith equation.
3. `irrigation_step.m` runs once an hour on the node. It tracks the water missing in the root zone, corrects it with the sensor, and waters before the crop suffers.
4. `build_c.m` turns that function into C, stored in the folder `c`. It has no libraries and no dynamic memory. `watering_node.slx` is the same node in Simulink.
5. `cloud_server.py` is a small local copy of the ThingSpeak web calls, with a dashboard. `send_to_cloud.m` sends two months of readings to it, one upload a day.

![Dashboard](results/dashboard.jpg)

## Checks

| Check | Result |
|---|---|
| Evaporation against Open-Meteo's FAO-56 values, season total | within 3.8% |
| Water balance over a season | closes to 0.0002 mm |
| Generated C code against MATLAB, 3,480 hours | within 0.000004 mm |
| Simulink against MATLAB | identical |
| Network down all season (Bologna 2024) | 450 mm instead of 446 mm, same yield |
| Sensor frozen from day 40, noticed after one day | 0.3% yield loss |

## Run it

```matlab
run_tests       % all checks, about 1 min
run_study       % the results above, about 1 min
run_sensor      % the soil sensor
```

For the dashboard, run `python cloud_server.py`, open http://127.0.0.1:8219, then run `send_to_cloud` in MATLAB.

The C check needs a compiler. Set the variable `CC` to its command, or it is skipped. `build_c` needs MATLAB Coder.

## Limits

- Everything is simulated. The field uses the same crop equations as the controller, but with uneven soil and dripping that the controller does not know about.
- The simulation assumes a frozen sensor is noticed after a day. That detection is not implemented on the node.
- The C code was tested on a PC, not on a microcontroller.
- One crop and one soil type are studied. Yield loss follows a simple FAO rule.

## Data and licence

- Weather and forecasts: [Open-Meteo](https://open-meteo.com), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), based on ERA5 from Copernicus/ECMWF and national weather services. `download_weather.py` fetches them again.
- Crop values: FAO Irrigation and Drainage Paper 56. Soil sensor equation: Topp et al. 1980.
- Code: [MIT](LICENSE).
