module sync_tb;


logic src_clk=0, dst_clk=0;
always #5 src_clk = ~src_clk;
always #13.5 dst_clk = ~dst_clk;

logic raw_rst_n = 0;

logic src_rst_n, dst_rst_n;
reset_sync u_rs_src (.clk(src_clk), .rst_n_in(raw_rst_n), .rst_n_out(src_rst_n));
reset_sync u_rs_dst (.clk(dst_clk), .rst_n_in(raw_rst_n), .rst_n_out(dst_rst_n));

logic d = 0, q;
sync_2ff #(.WIDTH(1)) u_s2 (.clk(dst_clk), .rst_n(dst_rst_n), .d(d), .q(q));

logic pulse_in = 0, pulse_out;

pulse_sync u_ps (.src_clk(src_clk), .src_rst_n(src_rst_n), .pulse_in(pulse_in), 
.dst_clk(dst_clk), .dst_rst_n(dst_rst_n), .pulse_out(pulse_out));

int sent = 0;
int recieved = 0;


always @(posedge dst_clk) begin
    if(pulse_out) begin
        recieved++;
    end
end

a_s2_delay: assert property (@(posedge dst_clk) disable iff(!dst_rst_n) (q == $past(d,2)))
    else
        $error("q does not equal what d was 2 edges earlier");

a_ps_one_cycle: assert property (@(posedge dst_clk) disable iff(!dst_rst_n) (pulse_out |=> (!pulse_out)))
    else
        $error("pulse_out stayed high for more than one cycle");


int errors = 0;

initial begin
    #33.7;
    raw_rst_n = 1;

    @(posedge dst_clk);
    #1;
    if(dst_rst_n !== 0)begin
        $error("dst_rst_n = %0d, expected = 0", dst_rst_n);
        errors++;
    end

    @(posedge dst_clk);
    #1;
    if(dst_rst_n !== 1)begin
        $error("dst_rst_n = %0d, expected = 1", dst_rst_n);
        errors++;
    end

    wait(src_rst_n == 1);


    for(int i = 0; i<200; i++)begin
        @(negedge src_clk);
        d = $urandom_range(1);
        repeat ($urandom_range(1,10)) @(negedge src_clk);
    end


    for(int i = 0; i<50; i++) begin
        @(negedge src_clk);
        pulse_in = 1;
        sent++;
        @(negedge src_clk);
        pulse_in = 0;
        repeat ($urandom_range(10,20)) @(negedge src_clk);
    end

    repeat(10) @(posedge dst_clk);

    if(sent != recieved)begin
        $error("sent = %0d, recieved = %0d", sent, recieved);
        errors++;
    end

    if(errors == 0)begin
        $display("ALL CASES PASSED, sent = %0d, recieved = %0d", sent, recieved);
    end
        else begin
            $display("TEST FAILED, errors = %0d", errors);
        end
    
$finish;
end
endmodule
