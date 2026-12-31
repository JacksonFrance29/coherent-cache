module reset_sync(
    input logic clk, rst_n_in, 
    output logic rst_n_out
);

(* ASYNC_REG = "TRUE" *) logic r1, r2;

always_ff@(posedge clk or negedge rst_n_in)begin
    if(!rst_n_in)begin
        r1<='0;
        r2<='0;
    end
    else begin
        r1<=1'b1;
        r2<=r1;
    end
end

assign rst_n_out = r2;

endmodule
