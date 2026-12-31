/*
 * File: irrigation_step.h
 *
 * MATLAB Coder version            : 4.3
 * C/C++ source code generated on  : 31-Dec-2026 18:38:33
 */

#ifndef IRRIGATION_STEP_H
#define IRRIGATION_STEP_H

/* Include Files */
#include <stddef.h>
#include <stdlib.h>
#include "rtwtypes.h"
#include "irrigation_step_types.h"

/* Function Declarations */
extern float irrigation_step(float s[2], float theta, boolean_T ok, float et0,
  float rain, const float fc[2], boolean_T online, float hour, float day, const
  struct0_T *p);
extern void irrigation_step_initialize(void);
extern void irrigation_step_terminate(void);

#endif

/*
 * File trailer for irrigation_step.h
 *
 * [EOF]
 */
