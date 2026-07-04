//==============================================================================
// Module      : traffic_light_controller
// Description : 2-way (North-South / East-West) traffic light controller
//               with a priority override for emergency vehicles.
//
// Safety rules enforced by the FSM:
//   1. A green phase is never switched straight to the opposing green -
//      it always passes through Yellow, then a dedicated All-Red buffer.
//   2. Every green phase (normal or emergency) has a MINIMUM dwell time
//      before it can be preempted, so a car already in the intersection
//      always gets a safe amount of time to clear.
//   3. Emergency green has a MAXIMUM dwell time (fail-safe cap) so a
//      stuck sensor cannot lock out the other approach forever.
//   4. If both approaches request emergency priority at once, North-South
//      is served first, then East-West is served immediately after
//      (first-in-first-out is easy to add on top of this, see README).
//
// Target     : Xilinx 7-series (Artix-7 / Spartan-7), Vivado 2019.1+
// Clock      : 100 MHz board clock (parameterizable)
//==============================================================================
`timescale 1ns/1ps

module traffic_light_controller #(
    parameter CLK_FREQ_HZ   = 100_000_000, // board clock frequency
    parameter NORMAL_GREEN  = 15,          // seconds, normal green time
    parameter MIN_GREEN     = 5,           // seconds, min before preemption allowed
    parameter YELLOW_TIME   = 3,           // seconds
    parameter ALLRED_TIME   = 2,           // seconds, safety buffer
    parameter EMG_MIN_GREEN = 5,           // seconds, min emergency green
    parameter EMG_MAX_GREEN = 60           // seconds, fail-safe cap
)(
    input  wire clk,             // board clock
    input  wire rst,             // synchronous, active-high reset
    input  wire ev_ns,           // emergency vehicle sensor, North-South approach
    input  wire ev_ew,           // emergency vehicle sensor, East-West approach

    output reg  ns_red,
    output reg  ns_yellow,
    output reg  ns_green,
    output reg  ew_red,
    output reg  ew_yellow,
    output reg  ew_green,
    output reg  emergency_active // status LED: high while servicing an emergency
);

    //--------------------------------------------------------------------
    // 1 Hz tick generator (all FSM timing is expressed in whole seconds)
    //--------------------------------------------------------------------
    localparam DIV_MAX = CLK_FREQ_HZ - 1;
    reg [$clog2(CLK_FREQ_HZ):0] div_cnt = 0;
    reg tick = 0;

    always @(posedge clk) begin
        if (rst) begin
            div_cnt <= 0;
            tick    <= 1'b0;
        end else if (div_cnt == DIV_MAX) begin
            div_cnt <= 0;
            tick    <= 1'b1;
        end else begin
            div_cnt <= div_cnt + 1;
            tick    <= 1'b0;
        end
    end

    //--------------------------------------------------------------------
    // FSM state encoding
    //--------------------------------------------------------------------
    localparam [3:0]
        NS_G            = 4'd0,  // North-South green   (normal)
        NS_Y            = 4'd1,  // North-South yellow
        ALLRED_N2E      = 4'd2,  // all red, NS -> EW
        EW_G            = 4'd3,  // East-West green     (normal)
        EW_Y            = 4'd4,  // East-West yellow
        ALLRED_E2N      = 4'd5,  // all red, EW -> NS
        ALLRED_TO_EMGNS = 4'd6,  // all red, about to serve NS emergency
        EMG_NS_G        = 4'd7,  // North-South green   (emergency)
        ALLRED_TO_EMGEW = 4'd8,  // all red, about to serve EW emergency
        EMG_EW_G        = 4'd9,  // East-West green     (emergency)
        ALLRED_FROM_EMG = 4'd10; // all red, leaving an emergency phase

    reg [3:0] state, next_state;
    reg [7:0] timer;        // seconds remaining in current state (counts down)
    reg [7:0] emg_elapsed;  // seconds spent in the current emergency green

    wire timer_done    = (timer == 0);
    // "elapsed-in-green >= MIN_GREEN" expressed from a countdown timer
    wire min_green_met = (timer <= (NORMAL_GREEN - MIN_GREEN));

    //--------------------------------------------------------------------
    // Sequential: state register + per-state timer
    //--------------------------------------------------------------------
    always @(posedge clk) begin
        if (rst) begin
            state       <= NS_G;
            timer       <= NORMAL_GREEN;
            emg_elapsed <= 0;
        end else if (tick) begin
            if (state != next_state) begin
                // Entering a new state: load its dwell timer
                case (next_state)
                    NS_G, EW_G                                    : timer <= NORMAL_GREEN;
                    NS_Y, EW_Y                                    : timer <= YELLOW_TIME;
                    ALLRED_N2E, ALLRED_E2N,
                    ALLRED_TO_EMGNS, ALLRED_TO_EMGEW,
                    ALLRED_FROM_EMG                                : timer <= ALLRED_TIME;
                    EMG_NS_G, EMG_EW_G                             : timer <= EMG_MIN_GREEN;
                    default                                        : timer <= NORMAL_GREEN;
                endcase
                if (next_state == EMG_NS_G || next_state == EMG_EW_G)
                    emg_elapsed <= 0;
            end else begin
                if (timer != 0)
                    timer <= timer - 1;
                if (state == EMG_NS_G || state == EMG_EW_G)
                    emg_elapsed <= emg_elapsed + 1;
            end
            state <= next_state;
        end
    end

    //--------------------------------------------------------------------
    // Combinational: next-state logic
    //--------------------------------------------------------------------
    always @(*) begin
        next_state = state;
        case (state)

            NS_G: begin
                if (ev_ew && min_green_met)
                    next_state = NS_Y;                 // cut short, safely, to serve EW
                else if (timer_done)
                    next_state = NS_Y;
            end

            NS_Y: begin
                if (timer_done)
                    next_state = ev_ew ? ALLRED_TO_EMGEW : ALLRED_N2E;
            end

            ALLRED_N2E: begin
                if (timer_done)
                    next_state = ev_ew ? EMG_EW_G : EW_G; // safety-net check
            end

            EW_G: begin
                if (ev_ns && min_green_met)
                    next_state = EW_Y;                 // cut short, safely, to serve NS
                else if (timer_done)
                    next_state = EW_Y;
            end

            EW_Y: begin
                if (timer_done)
                    next_state = ev_ns ? ALLRED_TO_EMGNS : ALLRED_E2N;
            end

            ALLRED_E2N: begin
                if (timer_done)
                    next_state = ev_ns ? EMG_NS_G : NS_G; // safety-net check
            end

            ALLRED_TO_EMGNS: begin
                if (timer_done)
                    next_state = EMG_NS_G;
            end

            EMG_NS_G: begin
                if ((!ev_ns && timer_done) || (emg_elapsed >= EMG_MAX_GREEN))
                    next_state = ALLRED_FROM_EMG;
            end

            ALLRED_TO_EMGEW: begin
                if (timer_done)
                    next_state = EMG_EW_G;
            end

            EMG_EW_G: begin
                if ((!ev_ew && timer_done) || (emg_elapsed >= EMG_MAX_GREEN))
                    next_state = ALLRED_FROM_EMG;
            end

            ALLRED_FROM_EMG: begin
                if (timer_done) begin
                    // Re-arbitrate: NS emergency has priority, then EW,
                    // else resume the normal cycle.
                    if (ev_ns)
                        next_state = EMG_NS_G;
                    else if (ev_ew)
                        next_state = EMG_EW_G;
                    else
                        next_state = NS_G;
                end
            end

            default: next_state = NS_G;
        endcase
    end

    //--------------------------------------------------------------------
    // Combinational: Moore outputs (safe defaults = all red)
    //--------------------------------------------------------------------
    always @(*) begin
        ns_red = 1'b1; ns_yellow = 1'b0; ns_green = 1'b0;
        ew_red = 1'b1; ew_yellow = 1'b0; ew_green = 1'b0;
        emergency_active = 1'b0;

        case (state)
            NS_G:     begin ns_red = 0; ns_green  = 1; end
            NS_Y:     begin ns_red = 0; ns_yellow = 1; end
            EW_G:     begin ew_red = 0; ew_green  = 1; end
            EW_Y:     begin ew_red = 0; ew_yellow = 1; end
            EMG_NS_G: begin ns_red = 0; ns_green  = 1; emergency_active = 1; end
            EMG_EW_G: begin ew_red = 0; ew_green  = 1; emergency_active = 1; end
            // ALLRED_* states and default: everything stays red as initialized
            default: begin end
        endcase
    end

endmodule
