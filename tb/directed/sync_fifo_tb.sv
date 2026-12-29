module sync_fifo_tb;
localparam int WIDTH = 32;
localparam int DEPTH = 8;

bit fill_phase, p, q;
int full_cycles = 0, empty_cycles = 0;


logic clk = 0;
always #5 clk = ~clk;
logic rst_n = 0;
logic push;
logic pop;
logic [WIDTH-1:0] wr_data;
logic full;
logic empty;
logic [WIDTH-1:0] rd_data;
logic [$clog2(DEPTH) : 0] count;

logic [WIDTH-1:0] model [$];
int errors = 0;

sync_fifo #(.WIDTH(WIDTH), .DEPTH(DEPTH)) dut (.*);

//tasks

task check(string what);
    if(count !== model.size())begin
        $error("%s: count = %0d, expected %0d", what, count, model.size());
        errors++;
    end
    if(full !== (model.size() == DEPTH))begin
        $error("%s: full = %0d, expected %0d", what, full, (model.size() == DEPTH));
        errors++;
    end
    if(empty !== (model.size() == 0))begin
        $error("%s: empty = %0d, expected = %0d", what, empty, (model.size() == 0));
        errors++;
    end
    if((model.size() !== 0) && (rd_data !== model[0]))begin
        $error("%s, rd_data = %0h, model = %0h", what, rd_data, model[0]);
        errors++;
    end
    
endtask

task cycle(input logic p, input logic q, input logic [WIDTH-1:0] d, input string what);
    logic pa, qa;
    @(negedge clk);
    rst_n = 1;
    push = p;
    pop = q;
    wr_data = d;

    pa = p && (model.size() < DEPTH);
    qa = q && (model.size() !== 0);
   
    if(qa)begin
        void'(model.pop_front());
    end
    if(pa)begin
        model.push_back(d);
    end

    @(posedge clk);
    #1;
    check(what);
endtask

task do_reset();
    @(negedge clk);
    rst_n = 0;
    push = 0;
    pop = 0;
    model.delete();

    @(posedge clk);
    #1;
    check("reset");
endtask

//directed checks

initial begin
do_reset();


for(int i = 0; i<DEPTH; i = i+1)begin
    cycle(1,0,i+1, "fill");
end

cycle(1,0,20,"failed push");

cycle(1,1,20,"push and pop");

while(model.size() > 0)begin
    cycle(0,1,0,"pop until empty");
end

cycle(0,1,0,"pop on empty");

for(int i = 0; i<10000; i++)begin
    fill_phase = ((i/500) % 2 == 0);
if($urandom_range(499) == 0)begin
    do_reset();
end
else begin
    p =($urandom_range(99)< (fill_phase ? 80: 20));
    q = ($urandom_range(99) < (fill_phase? 20: 80));
    cycle(p,q,$urandom, "random");
end

if(full)begin
    full_cycles = full_cycles + 1;
end
if(empty)begin
    empty_cycles = empty_cycles + 1;
end
end

if(errors == 0)begin
    $display("ALL CASES PASSED");
end
else begin
    $display("TEST FAILED, errors = %0d", errors);
end

$display("full_cycles = %0d, empty_cycles = %0d", full_cycles, empty_cycles);

$finish;
end
endmodule






