module skid_buffer_tb;
localparam int WIDTH = 32;

logic clk = 0, rst_n = 0, in_valid, out_ready;
logic [WIDTH - 1:0] in_data;
logic in_ready, out_valid;
logic [WIDTH-1:0] out_data;

logic [WIDTH-1:0] model [$];
int errors = 0, outs = 0;
bit in_fire, out_fire;
logic [WIDTH-1:0] next_val = 1;
int stall_len = 0;

covergroup cg_cycle;
    cp_occ: coverpoint model.size(){
        bins empty = {0};
        bins one = {1};
        bins full = {2};
    }
    cp_in: coverpoint in_fire;
    cp_out: coverpoint out_fire;
    x_fires: cross cp_in, cp_out;
endgroup

cg_cycle cg_c= new();

covergroup cg_stall;
    cp_stall: coverpoint stall_len{
        bins one = {1};
        bins short = {2,3};
        bins long = {[4:$]};
    }
endgroup

cg_stall cg_s = new();


always #5 clk = ~clk;
skid_buffer #(.WIDTH(WIDTH)) dut (.*);
bind skid_buffer skid_buffer_sva #(.WIDTH(WIDTH)) u_sva (.*);

task automatic cycle(bit iv, logic [WIDTH-1:0] id, bit ordy, string what);
    @(negedge clk);
    rst_n = 1;
    in_valid = iv;
    in_data = id;
    out_ready = ordy;
    #1;
    in_fire = in_valid & in_ready;
    out_fire = out_valid & out_ready;

    if(out_fire)begin
        if(model.size() == 0)begin
            $error("what = %s, time = %0d, out_data = %0d", what, $time, out_data);
            errors = errors + 1;
        end
        else begin
            if(out_data !== model[0])begin
                $error("what = %s, out_data = %0d, model[0] = %0d", what, out_data, model[0]);
                errors = errors + 1;
            end
            void'(model.pop_front());
            outs++;
        end
    end

    if(in_fire) begin
        model.push_back(in_data);
    end

    if(model.size() >2)begin
        $error("what = %s, model.size = %0d, expected <=2", what, model.size());
        errors = errors + 1;
    end

    cg_c.sample();

    if(out_valid && !out_ready)begin
        stall_len++;
    end
    else if(stall_len>0) begin
        cg_s.sample();
        stall_len = 0;
    end

    @(posedge clk);
endtask

task automatic do_reset();
    @(negedge clk);
    rst_n = 0;
    in_valid = 0;
    out_ready = 0;
    model.delete();

    @(posedge clk);
    #1;
    if(out_valid !== '0 || in_ready !== 1'b1)begin
        $error("rst_n = %0d, out_valid = %0d, in_ready = %0d", rst_n, out_valid, in_ready);
        errors++;
        end

endtask

initial begin
    int start_outs;
    bit iv, ordy, fast_in;

    do_reset();

    start_outs = outs;
//throughput
    for(int i = 0; i<100; i++)begin
        cycle(1, next_val, 1, "throughput");
        if(in_fire)begin
            next_val++;
        end
    end

    if(outs - start_outs < 99)begin
        $error("throughput : outs = %0d, start_outs = %0d", outs, start_outs);
        errors++;
    end

    for(int j = 0; j<4; j++)begin
        cycle(1, next_val, 0, "stall");
        if(in_fire)begin
            next_val++;
        end
    end

    #1;

    if(model.size() !== 2)begin
        $error("stall, model.size() = %0d, expected = 2", model.size());
        errors++;
    end

    if(in_ready !== 0)begin
        $error("stall, in_ready = %0d, expected = 0", in_ready);
        errors++;
    end
//random tests
    for(int i = 0; i<10000; i++)begin
        fast_in = ((i/500) % 2 == 0);
        if(in_valid && !in_fire)begin
            iv = 1'b1;
        end
        else begin
            iv = fast_in? ($urandom_range(99) < 90) : ($urandom_range (99) < 30);
        end

        ordy = fast_in? ($urandom_range(99) < 30) : ($urandom_range(99) < 90);

        cycle(iv, next_val, ordy, "random");

        if(in_fire)begin
            next_val++;
        end
    end 


//drain
    for(int i = 0; i<5; i++)begin
        cycle(0, next_val, 1, "drain");
    end

    if(model.size()!== 0)begin
        $error("Drain, model.size() = %0d, expected = 0", model.size());
        errors++;
    end

    if(errors == 0)begin
        $display("ALL CASES PASSED, outs = %0d", outs);
    end
    else begin
        $display("ERRORS = %0d", errors);
    end

    $display("cg_cycle coverage = %0.1f%%", cg_c.get_coverage());
    $display("cg_stall coverage = %0.1f%%", cg_s.get_coverage());


    $finish;
end
endmodule