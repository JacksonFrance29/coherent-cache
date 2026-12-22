module en_reg #(parameter int WIDTH = 8)(
input logic clk, rst_n, clr, en,
input logic [WIDTH-1 : 0] d,
output logic [WIDTH-1: 0] q

);

always_ff @(posedge clk) begin
    if(~rst_n)begin
        q <= '0;
    end
    else if(clr) begin
        q<= '0;
    end
    else if(en) begin
        q <= d;
    end
    else begin
        q <= q;
    end
end

endmodule





