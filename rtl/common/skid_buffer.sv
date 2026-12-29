module skid_buffer#(parameter int WIDTH = 32)(
    input logic clk, rst_n, in_valid, out_ready,
    input logic [WIDTH-1:0] in_data,
    output logic in_ready, out_valid,
    output logic [WIDTH-1:0] out_data

);

logic [WIDTH-1:0] skid_data; 
logic skid_valid;




always_ff@(posedge clk)begin
    if(!rst_n)begin
        out_valid <= '0;
        skid_valid <= '0;
    end
    else begin
    if(out_ready)begin
        out_valid <= '0;
    end
    if(skid_valid && out_ready)begin
        out_data<=skid_data;
        out_valid<=1'b1;
        skid_valid<= '0;
    end
    if((in_ready && in_valid))begin
        if(!out_valid || out_ready)begin
            out_data <= in_data;
            out_valid <= 1'b1;
        end
        else begin
            skid_data <= in_data;
            skid_valid <=1'b1;
        end
    end
     
    end
end





assign in_ready = !skid_valid;


endmodule
