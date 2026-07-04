//==============================================================================
// Testbench : traffic_light_tb
// Purpose   : Functional simulation of traffic_light_controller in
//             Vivado's XSim (or ModelSim). Speeds up the 1 Hz tick so the
//             whole test runs in a few microseconds of simulation time.
//
// Scenarios exercised:
//   1. Normal NS/EW cycling after reset.
//   2. A single emergency vehicle arriving on the East-West approach
//      while North-South is green (checks the "cut short safely" path).
//   3. Simultaneous emergency requests on both approaches (checks the
//      NS-then-EW priority arbitration).
//==============================================================================
`timescale 1ns/1ps

module traffic_light_tb;

    reg clk = 0;
    reg rst = 1;
    reg ev_ns = 0;
    reg ev_ew = 0;

    wire ns_red, ns_yellow, ns_green;
    wire ew_red, ew_yellow, ew_green;
    wire emergency_active;

    // Small parameters + fast tick divider so simulation finishes quickly.
    // CLK_FREQ_HZ = 10 means 10 clock edges = 1 simulated "second".
    traffic_light_controller #(
        .CLK_FREQ_HZ   (10),
        .NORMAL_GREEN  (8),
        .MIN_GREEN     (3),
        .YELLOW_TIME   (2),
        .ALLRED_TIME   (2),
        .EMG_MIN_GREEN (3),
        .EMG_MAX_GREEN (15)
    ) dut (
        .clk              (clk),
        .rst              (rst),
        .ev_ns            (ev_ns),
        .ev_ew            (ev_ew),
        .ns_red           (ns_red),
        .ns_yellow        (ns_yellow),
        .ns_green         (ns_green),
        .ew_red           (ew_red),
        .ew_yellow        (ew_yellow),
        .ew_green         (ew_green),
        .emergency_active (emergency_active)
    );

    // 10 ns period clock (100 MHz-style, but frequency is irrelevant
    // for a functional test since CLK_FREQ_HZ above is overridden)
    always #5 clk = ~clk;

    initial begin
        $monitor("t=%0t ns[r=%b y=%b g=%b] ew[r=%b y=%b g=%b] EMG=%b (ev_ns=%b ev_ew=%b)",
                  $time, ns_red, ns_yellow, ns_green,
                  ew_red, ew_yellow, ew_green,
                  emergency_active, ev_ns, ev_ew);

        rst = 1;
        repeat (5) @(posedge clk);
        rst = 0;

        // --- Scenario 1: let a normal cycle or two run ---
        #2000;

        // --- Scenario 2: emergency vehicle on East-West approach ---
        ev_ew = 1;
        #1500;
        ev_ew = 0;

        // let it settle back to normal cycling
        #1500;

        // --- Scenario 3: simultaneous NS + EW emergency requests ---
        ev_ns = 1;
        ev_ew = 1;
        #2500;
        ev_ns = 0;
        ev_ew = 0;

        #2000;
        $display("Simulation complete.");
        $finish;
    end

endmodule
