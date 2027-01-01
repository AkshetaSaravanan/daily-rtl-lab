// Day 01: Synchronous Rising Edge Detector
module edge_detector (
    input  logic clk,
    input  logic rst_n,
    input  logic sig_in,
    output logic rising_edge
);

    logic sig_d;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            sig_d <= 1'b0;
        else
            sig_d <= sig_in;
    end

    assign rising_edge = sig_in & ~sig_d;

endmodule
