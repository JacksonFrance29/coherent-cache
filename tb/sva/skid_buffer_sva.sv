module skid_buffer_sva #(parameter int WIDTH = 32)(
    input logic clk, rst_n, in_valid, in_ready, out_valid, out_ready,
    input logic [WIDTH-1:0] in_data, out_data
);
logic in_fire, out_fire;
logic [1:0] occ;
assign in_fire = in_valid && in_ready;
assign out_fire = out_valid && out_ready;

    always_ff @(posedge clk) begin
        if(!rst_n)begin
            occ <=0;
        end
        else if(in_fire && !out_fire)begin
            occ <= occ + 1;
        end
        else if(out_fire && !in_fire)begin
            occ<=occ-1;
        end
    end

a_occ_out_valid: assert property (@(posedge clk) disable iff(!rst_n) (occ !== 0) == (out_valid))
    else
        $error("out_valid doesn't match item count");
a_occ_in_ready: assert property (@(posedge clk) disable iff(!rst_n) (occ == 2) ==  (!in_ready))
    else
        $error("in_ready doesn't match item count");
    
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
