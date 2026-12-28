package hello_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"


class reg_txn;
rand bit rst_n;
rand bit clr;
rand bit en;
rand bit [7:0] d;

constraint r_rst{rst_n dist {0:=1, 1:=19};}
constraint r_clr{clr dist {0:=9, 1:=1};}
constraint r_en{en dist{0:=1, 1:=1};}
constraint r_d   { d     dist {8'h00 := 1, 8'hFF := 1, [8'h01:8'hFE] :/ 8}; }

function void print();
        $display("rst_n=%b, clr=%b, en=%b, d=%b", rst_n, clr, en, d);
endfunction

endclass





class hello_test extends uvm_test;

`uvm_component_utils(hello_test)

reg_txn tx;

function new(string name, uvm_component parent);
super.new(name, parent);
endfunction

task run_phase(uvm_phase phase);
phase.raise_objection(this);

tx = new();

for(int i = 0; i<5; i++)begin
    if(!tx.randomize())


  `uvm_fatal("RAND", "randomize failed")
                `uvm_info("TXN", $sformatf("rst_n=%b clr=%b en=%b d=%b",
                                           tx.rst_n, tx.clr, tx.en, tx.d), UVM_LOW)
            end

            phase.drop_objection(this);
        endtask
    endclass
endpackage