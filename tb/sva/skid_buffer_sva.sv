module skid_buffer_sva #(parameter int WIDTH = 32)(
    input logic clk, rst_n, in_valid, in_ready, out_valid, out_ready,
    input logic [WIDTH-1:0] in_data, out_data
);

a_out_valid_hold: assert property (@(posedge clk) disable iff(!rst_n) (out_valid && !out_ready) |=> out_valid)
    else
        $error("out_valid dropped while stalled");

a_out_data_stable: assert property(@(posedge clk) disable iff(!rst_n) (out_valid && !out_ready) |=> ($stable(out_data)))
    else
        $error("out_data changed the edge after a stall");

a_full_has_output: assert property(@(posedge clk) disable iff(!rst_n) (!in_ready) |-> out_valid)
    else
        $error("out_valid is low when buffer is full");

a_in_valid_hold: assert property(@(posedge clk) disable iff(!rst_n) (in_valid && ! in_ready) |=> (in_valid))
    else
        $error("in_valid dropped whhile stalled");

a_in_data_stable: assert property(@(posedge clk) disable iff (!rst_n) (in_valid && !in_ready) |=> ($stable(in_data)))
    else
        $error("in_data changed the edge after a stall");



endmodule
