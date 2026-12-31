module async_fifo #(
    parameter int WIDTH = 32,
    parameter int DEPTH = 8
)(
    input logic wr_clk, wr_rst_n, push,
    input logic [WIDTH-1:0] wr_data,
    input logic rd_clk, rd_rst_n, pop,
    
    output logic [WIDTH-1:0] rd_data,
    output logic full,empty
);


localparam int AW = $clog2(DEPTH);
localparam int PW = AW + 1;

/* verilator lint_off UNUSEDSIGNAL */
logic [PW-1:0] wr_bin,  rd_bin;
/* verilator lint_on UNUSEDSIGNAL */
logic [PW-1:0] wr_gray, rd_gray, wr_gray_rd, rd_gray_wr;


logic [WIDTH-1:0] mem [DEPTH-1:0];


always_ff@(posedge wr_clk)begin
    if(push && !full)begin
        mem[wr_bin[AW-1:0]]<=wr_data;
    end
end


gray_counter #(.WIDTH(PW)) u_wr(
    .clk(wr_clk),
    .rst_n(wr_rst_n),
    .inc(push && !full),
    .bin(wr_bin),
    .gray(wr_gray)
);

gray_counter #(.WIDTH(PW)) u_rd(
    .clk(rd_clk),
    .rst_n(rd_rst_n),
    .inc(pop && !empty),
    .bin(rd_bin),
    .gray(rd_gray)
);

sync_2ff #(.WIDTH(PW)) u_sync_wr2rd(
    .clk(rd_clk),
    .rst_n(rd_rst_n),
    .d(wr_gray),
    .q(wr_gray_rd)
);

sync_2ff #(.WIDTH(PW)) u_sync_rd2wr(
    .clk(wr_clk),
    .rst_n(wr_rst_n),
    .d(rd_gray),
    .q(rd_gray_wr)
);

assign empty = (rd_gray == wr_gray_rd);
assign full = (wr_gray == {~rd_gray_wr[PW-1:PW-2], rd_gray_wr[PW-3:0]});
assign rd_data = mem[rd_bin[AW-1:0]];

endmodule


