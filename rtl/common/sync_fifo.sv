module sync_fifo #(
    parameter int WIDTH = 32,
    parameter int DEPTH = 8
    )(
input logic clk, rst_n, push, pop,
input logic [WIDTH-1:0] wr_data,
output logic full, empty,
output logic [WIDTH-1:0] rd_data,
output logic [$clog2(DEPTH):0] count

);
localparam int CW = $clog2(DEPTH) + 1;
logic [$clog2(DEPTH) - 1:0] rd_ptr;
logic [$clog2(DEPTH) - 1:0] wr_ptr;
logic [WIDTH-1 :0] mem [DEPTH-1:0];
logic popa, pusha;

always_ff@(posedge clk)begin
    if(!rst_n)begin
        wr_ptr <= '0;
        rd_ptr <= '0;
        count <= '0;
    end
    else begin
        if(push && (!full)) begin
            mem[wr_ptr] <= wr_data;
            wr_ptr <= wr_ptr + 1'b1;
        end

        if(pop && (!empty)) begin
            rd_ptr <= rd_ptr + 1'b1; 
        end

        count <= pusha?(popa? count:  count + 1'b1) : (popa? count-1'b1 : count);
    end
end


assign popa = (pop && (!empty));
assign pusha = (push && (!full));
assign rd_data = mem[rd_ptr];
assign full = (count == CW'(DEPTH));
assign empty = (count == '0);


endmodule

