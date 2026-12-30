module pulse_sync(
  input logic src_clk, src_rst_n, pulse_in, dst_clk, dst_rst_n, 
  output logic pulse_out
);
  
logic t_reg;
logic prev;
logic synced;
  
  
always_ff@(posedge src_clk)begin
  if(!src_rst_n)begin
    t_reg<= '0;
end
  else begin
    if(pulse_in)begin
      t_reg<=~t_reg;
    end
  end
end

always_ff@(posedge dst_clk)begin
    if(!dst_rst_n)begin
        prev<='0;
    end
      else begin
        prev<=synced;
      end
end

  sync_2ff #(.WIDTH(1)) u_sync(
    .clk(dst_clk),
    .rst_n(dst_rst_n),
    .d(t_reg),
    .q(synced)

  );



 assign pulse_out = synced ^ prev;


endmodule
    
