module gray_counter #(parameter int WIDTH = 4)(
    input logic clk, rst_n, inc,
    output logic [WIDTH-1:0] bin, gray
);

always_ff @(posedge clk)begin
    if(!rst_n)begin
        bin<='0;
        gray<='0;
    end
    else begin
        if(inc)begin
            bin<=bin+1'b1;
            gray <= bin2gray(bin + 1'b1);
        end
    end
end


function automatic logic [WIDTH-1:0] bin2gray(input logic [WIDTH-1:0] x);
  return  x ^ (x>>1);
endfunction        

endmodule
