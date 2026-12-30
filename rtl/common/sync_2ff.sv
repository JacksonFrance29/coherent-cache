module sync_2ff #(parameter int WIDTH  = 1)(
  input logic clk, rst_n,
  input logic [WIDTH-1:0] d,
  output logic [WIDTH-1:0] q
);

  (* ASYNC_REG = "TRUE" *) logic [WIDTH-1:0] ff1;
  (* ASYNC_REG = "TRUE" *) logic [WIDTH-1:0] ff2;


  always_ff@(posedge clk)begin
    if(!rst_n)begin
      ff1<='0;
      ff2<='0;
    end
    else begin 
      ff1<=d;
      ff2<=ff1;
    end
  end


  assign q  = ff2;

endmodule
