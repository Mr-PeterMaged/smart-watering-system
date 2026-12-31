/*
 * File: irrigation_step.c
 *
 * MATLAB Coder version            : 4.3
 * C/C++ source code generated on  : 31-Dec-2026 18:38:33
 */

/* Include Files */
#include "irrigation_step.h"

/* Function Definitions */

/*
 * IRRIGATION_STEP  Hourly decision on the sensor node. Generates C for a small microcontroller.
 *  s: [estimated depletion mm; water still to give mm]. theta: soil moisture, ok: sensor is plausible.
 *  et0, rain: last hour, mm. fc: rain forecast for the next 24 h and 48 h, mm; online: forecast is fresh.
 * Arguments    : float s[2]
 *                float theta
 *                boolean_T ok
 *                float et0
 *                float rain
 *                const float fc[2]
 *                boolean_T online
 *                float hour
 *                float day
 *                const struct0_T *p
 * Return Type  : float
 */
float irrigation_step(float s[2], float theta, boolean_T ok, float et0, float
                      rain, const float fc[2], boolean_T online, float hour,
                      float day, const struct0_T *p)
{
  float water;
  float b;
  float c;
  float f_tmp;
  float d;
  float u1;
  float taw_tmp;
  float q;

  /* CROP_STATE  Crop factor, total and readily available water (mm) on a day after planting. */
  b = p->grow[0] + p->grow[1];
  c = b + p->grow[2];
  f_tmp = p->grow[0] * 0.5F;
  if (day <= p->grow[0]) {
    d = p->kc[0];
  } else if (day <= b) {
    d = p->kc[0] + (p->kc[1] - p->kc[0]) * (day - p->grow[0]) / p->grow[1];
  } else if (day <= c) {
    d = p->kc[1];
  } else {
    u1 = (day - c) / ((c + p->grow[3]) - c);
    if (1.0F < u1) {
      u1 = 1.0F;
    }

    d = p->kc[1] + (p->kc[2] - p->kc[1]) * u1;
  }

  taw_tmp = p->fc - p->wp;
  u1 = (day - f_tmp) / (b - f_tmp);
  if (0.0F > u1) {
    u1 = 0.0F;
  }

  if (1.0F < u1) {
    u1 = 1.0F;
  }

  c = 1000.0F * taw_tmp * (p->root[0] + (p->root[1] - p->root[0]) * u1);
  f_tmp = p->pf * c;
  q = s[1];
  u1 = (c - s[0]) / (c - f_tmp);
  if (0.0F > u1) {
    u1 = 0.0F;
  }

  if (1.0F < u1) {
    u1 = 1.0F;
  }

  d = (s[0] + d * et0 * u1) - rain;

  /*  water balance */
  if (ok && (theta > p->wp * 0.5F) && (theta < p->sat)) {
    u1 = (p->fc - theta) / taw_tmp * c;
    if (0.0F > u1) {
      u1 = 0.0F;
    }

    d += p->k * (u1 - d);
  }

  /*  corrected by the sensor */
  if (0.0F > d) {
    d = 0.0F;
  }

  if (c < d) {
    d = c;
  }

  if ((hour == p->hour) && (s[1] <= 0.0F)) {
    c = 0.0F;
    b = 1.0F;
    if (online) {
      c = p->rainuse * fc[0];
      if (p->rainuse * fc[1] >= 0.6F * d) {
        b = 1.2F;
      }
    }

    /*  real rain is coming: wait a little longer */
    if (d >= p->margin * b * f_tmp) {
      q = d - c;
      if (0.0F > q) {
        q = 0.0F;
      }

      if (q < 3.0F) {
        q = 0.0F;
      }
    }
  }

  water = p->rate;
  if (q < water) {
    water = q;
  }

  q -= water;
  u1 = d - water;
  if (0.0F > u1) {
    u1 = 0.0F;
  }

  s[0] = u1;
  s[1] = q;
  return water;
}

/*
 * Arguments    : void
 * Return Type  : void
 */
void irrigation_step_initialize(void)
{
}

/*
 * Arguments    : void
 * Return Type  : void
 */
void irrigation_step_terminate(void)
{
  /* (no terminate code required) */
}

/*
 * File trailer for irrigation_step.c
 *
 * [EOF]
 */
