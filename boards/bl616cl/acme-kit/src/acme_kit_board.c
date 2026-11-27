/****************************************************************************
 * vendor/acme/boards/bl616cl/acme-kit/src/acme_kit_board.c
 *
 * Licensed to the Apache Software Foundation (ASF) under one or more
 * contributor license agreements.  See the NOTICE file distributed with
 * this work for additional information regarding copyright ownership.  The
 * ASF licenses this file to you under the Apache License, Version 2.0 (the
 * "License"); you may not use this file except in compliance with the
 * License.  You may obtain a copy of the License at
 *
 *   http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS, WITHOUT
 * WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.  See the
 * License for the specific language governing permissions and limitations
 * under the License.
 *
 ****************************************************************************/

/****************************************************************************
 * Included Files
 ****************************************************************************/

#include <nuttx/config.h>

#include "bl616cl_board_common.h"

/****************************************************************************
 * Public Functions
 ****************************************************************************/

/****************************************************************************
 * Name: bl616cl_board_initialize
 *
 * Description:
 *   Register the peripherals that depend on this board's wiring. The SDK
 *   common bring-up calls it after the chip drivers are ready. The UART0
 *   console needs nothing here; see the SDK ai-m64p-32s-kit board for GPIO,
 *   I2C, SPI, PWM, ADC and UART1 examples.
 *
 ****************************************************************************/

void bl616cl_board_initialize(void)
{
}
