// Day 02: Self-Checking Testbench + SVA for Rising Edge Detector
`timescale 1ns/1ps

module edge_detector_tb;

    logic clk;
    logic rst_n;
    logic sig_in;
    logic rising_edge;

    // Instantiate Device Under Test (DUT)
    edge_detector dut (
        .clk         (clk),
        .rst_n       (rst_n),
        .sig_in      (sig_in),
        .rising_edge (rising_edge)
    );

    // 100 MHz Clock Generation (10ns period)
    initial clk = 0;
    always #5 clk = ~clk;

    // SystemVerilog Assertion (SVA): Output pulse must NEVER stay HIGH for 2 consecutive cycles
    property p_single_cycle_pulse;
        @(posedge clk) disable iff (!rst_n)
        rising_edge |=> !rising_edge;
    endproperty
    assert property (p_single_cycle_pulse)
        else $error("FAIL: rising_edge stayed high for more than 1 cycle!");

    // Stimulus & Self-Checks
    initial begin
        $dumpfile("edge_detector.vcd");
        $dumpvars(0, edge_detector_tb);

        // 1. Reset state check
        rst_n  = 0;
        sig_in = 0;
        #20;
        rst_n  = 1;
        @(posedge clk);

        // 2. Multi-cycle HIGH input (should trigger only ONE pulse)
        #1 sig_in = 1;
        @(posedge clk); // Pulse happens here
        #1 assert (rising_edge === 1'b1) else $error("FAIL: Missed rising edge!");
        @(posedge clk); // Next cycle: sig_in still 1, output must drop to 0
        #1 assert (rising_edge === 1'b0) else $error("FAIL: Output did not return to 0!");

        // 3. Falling edge check (1 -> 0 should NOT trigger)
        #1 sig_in = 0;
        @(posedge clk);
        #1 assert (rising_edge === 1'b0) else $error("FAIL: Triggered on falling edge!");

        $display("PASS: All edge_detector test cases and assertions passed!");
        $finish;
    end

endmodule
