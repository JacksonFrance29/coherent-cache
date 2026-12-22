module tb_top;
logic clk = 0;
always #5 clk = ~clk;


reg_if #(.WIDTH(8)) rif (clk);

en_reg #(.WIDTH(8)) dut(
    .clk(clk),
    .rst_n(rif.rst_n),
    .clr(rif.clr),
    .en(rif.en),
    .d(rif.d),
    .q(rif.q)
);

int errors = 0;
logic [7:0] expected = 0;


class reg_txn;

rand bit rst_n;
rand bit clr;
rand bit en;
rand bit [7:0] d;

function void print();
        $display("rst_n=%b, clr=%b, en=%b, d=%b", rst_n, clr, en, d);
endfunction

endclass

reg_txn tx;





initial begin

    @(negedge clk);         //directed stimulus
    rif.rst_n = 0;          //reset, not enabled, clr, input d set
    rif.en = 0;
    rif.clr = 1;
    rif.d = 8'b10101010;

    @(negedge clk);         //reset removed, clr is still enabled
    rif.rst_n = 1;
    rif.en = 1;

    @(posedge clk);         //check to see if q is 0 due to clr
    #1
    if(rif.q !== 8'b00000000)begin
         $error("q=%0b, expected 00000000", rif.q);
         errors = errors + 1;
    end

    @(negedge clk);         //turn clr off
    rif.clr = 0;


    @(posedge clk);         //check to see if q contains d, because enable is on
    #1
    if(rif.q !== 8'b10101010) begin
        $error("q=%0b, expected 10101010", rif.q);
        errors = errors + 1;
    end

    @(negedge clk);         //turn enable off
    rif.en = 0;

    @(posedge clk);         //check to see that q contains its previous value
    #1
    if(rif.q !== 8'b10101010)begin
        $error("q=%0b, expected 10101010", rif.q);
        errors = errors + 1;
    end

    @(negedge clk);
    rif.rst_n = 0;          //reset beats enable, q goes from 10101010 to 0
    rif.d = 8'b11111111;
    rif.clr = 0;
    rif.en = 1;

    @(posedge clk);
    #1                      
    if(rif.q !== 8'b00000000)begin
        $error("rif.q = %0b, expected = 00000000", rif.q);
        errors = errors + 1;
    end

    @(negedge clk);         //en off and d changed, q must stay at 0
    rif.rst_n = 1;
    rif.en = 0;
    rif.d = 8'b10011001;

    @(posedge clk);
    #1
    if(rif.q !== 8'b00000000)begin
        $error("rif.q = %0b, expected = 00000000", rif.q);
        errors = errors + 1;
    end

    tx = new();
   for(int i = 0; i<200; i++)begin                      //random stimulus vs expected
        @(negedge clk);
        if(!tx.randomize()) $fatal(1, "randomize failed");
        rif.rst_n = tx.rst_n;
        rif.clr = tx.clr;
        rif.en = tx.en;
        rif.d = tx.d;
        if (i < 5) tx.print();

        if(!rif.rst_n) expected = '0;
        else if(rif.clr) expected = '0;
        else if(rif.en) expected = rif.d;
   
    

        @(posedge clk);
        #1;
        if(rif.q !== expected)begin
            $error("cycle %0d: q = %0b, expected = %0b", i, rif.q, expected);
            errors = errors + 1;
        end
   end


    #1
    if(errors == 0)begin    //Display module passed if no errors, else display error count and module failed
        $display("reg check passed");
    end else begin
            $display("errors = %0d, reg check failed", errors);
        end
    


    $finish;
    end
    endmodule
    

