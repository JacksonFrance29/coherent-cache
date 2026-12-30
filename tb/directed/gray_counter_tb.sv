module gray_counter_tb;
localparam int WIDTH = 4;

logic clk = 0, rst_n = 0, inc=0;
logic [WIDTH-1:0] bin, gray;


logic [WIDTH-1:0] exp_bin = '0;
int errors = 0;

always #5 clk = ~clk;
gray_counter #(.WIDTH(WIDTH)) dut (.*);

function automatic logic [WIDTH-1:0] gray2bin(input logic [WIDTH-1:0] g);
    logic[WIDTH-1:0] b;
    b[WIDTH-1] = g[WIDTH-1];
    for(int i = WIDTH-2; i>=0; i--)begin
        b[i] = b[i+1] ^ g[i];
    end
    return b;
endfunction

a_one_bit_change: assert property (@(posedge clk) disable iff(!rst_n) ($countones(gray ^ $past(gray)) <= 1))
    else
        $error("More than one gray code bit changed in the same clk cycle");

covergroup cg_bin;
    cp_bin: coverpoint bin;
endgroup

cg_bin cg_b = new();

initial begin
    @(negedge clk);
    rst_n = 1;

    for(int i = 0; i<200; i++)begin
        @(negedge clk);
        inc = $urandom_range(99) < 70;
        if(inc)begin
            exp_bin++;
        end

        @(posedge clk);
        #1;
        if(bin !== exp_bin)begin
            $error("bin = %0b, exp_bin = %0b", bin, exp_bin);
            errors++;
        end
        if(gray2bin(gray) !== bin)begin
            $error("gray2bin(gray) = %0b, expected = %0b", gray2bin(gray), bin);
            errors++;
        end

        cg_b.sample();
        end


if(errors == 0)begin
    $display("ALL CASES PASSED");
end
    else begin
        $display("FAILED: ERRORS = %0d", errors);
    end


$display("cg_bin coverage = %0.1f%%", cg_b.get_coverage());


$finish;
end
endmodule




