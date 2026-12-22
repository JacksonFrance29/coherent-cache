interface reg_if #(parameter int WIDTH = 8) (input logic clk);
logic rst_n, clr, en;
logic [WIDTH-1:0] d;
logic [WIDTH-1:0] q;
endinterface
