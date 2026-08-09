# 🚦 FPGA Traffic Light Controller with Emergency Vehicle Priority Override

## 📌 Overview

This project implements a **4-way Traffic Light Controller** using a
**Moore FSM in Verilog HDL**, designed for FPGA (Vivado / Xilinx
7-series).

------------------------------------------------------------------------

## 🧠 System Description

The controller manages: - Main Road 1 (M1) - Side Road (S) - Main
Turning Lane (MT) - Main Road 2 (M2)

Ensures: - Safe transitions (no conflicting greens) - Deterministic
timing using counter - Expandable architecture

------------------------------------------------------------------------

## 📁 Project Structure

    FPGA-Traffic-Light-Controller/
    │
    ├── rtl/
    │   └── traffic_light_controller.v
    │
    ├── sim/
    │   └── tb_traffic_light_controller.v
    │
    ├── docs/
    │   ├── architecture.png
    │   ├── flowchart.png
    │   └── waveform.png
    │
    ├── constraints/
    │   └── traffic_light.xdc
    │
    ├── LICENSE
    └── README.md

------------------------------------------------------------------------

## 🏗️ Architecture Diagram

![Architecture](docs/architecture.png)

------------------------------------------------------------------------

## 🔄 Flowchart

![Flowchart](docs/flowchart.png)

------------------------------------------------------------------------

## 📊 Waveform Output

Simulation waveform showing FSM transitions, counter, and outputs:

![Waveform](docs/waveform.png)

------------------------------------------------------------------------

## ⚙️ FSM States

  State   Description
  ------- ------------------
  S0      M1 & MT Green
  S1      M1 & MT Yellow
  S2      Side Road Green
  S3      Side Road Yellow
  S4      M2 Green
  S5      M2 Yellow

------------------------------------------------------------------------

## ⏱️ Timing

-   Counter: 0--15
-   Each state duration controlled by counter
-   Reset initializes system to S0

------------------------------------------------------------------------

## ▶️ Simulation

### Run in QuestaSim / ModelSim

    vsim tb_traffic_light_controller
    run -all

------------------------------------------------------------------------

## 🛠️ Tools Used

-   Vivado (Xilinx)
-   ModelSim / QuestaSim
-   Verilog HDL

------------------------------------------------------------------------

## 🚀 Future Improvements

-   Emergency Vehicle Priority Logic 🚑
-   Sensor-based Adaptive Control
-   Pedestrian Signals
-   IoT Monitoring Dashboard

------------------------------------------------------------------------

## 📜 License

MIT License

------------------------------------------------------------------------

## 👨‍💻 Author

Neel Raval