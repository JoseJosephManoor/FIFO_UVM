class virtual_sequence extends uvm_sequence;
`uvm_object_utils(virtual_sequence)
`uvm_declare_p_sequencer(virtual_sequencer)
wr_sequencer wr_seqrh;
rd_sequencer rd_seqrh;
rst_sequencer rst_seqrh;

function new(string name="virtual_sequence");
   super.new(name);
endfunction

task pre_body();
   wr_seqrh=p_sequencer.wr_seqrh;
   rd_seqrh=p_sequencer.rd_seqrh;
   rst_seqrh=p_sequencer.rst_seqrh;
endtask
task body();
   `uvm_info(get_type_name(),"Base sequence, nothing is run", UVM_LOW) 
endtask
task do_reset(int unsigned hold=20, int unsigned gap=0);
   rst_seqs s=rst_seqs::type_id::create("s");
   s.hold=hold;
   s.gap=gap;
   s.start(rst_seqrh);
endtask

task do_write(int unsigned n,bit en=1);
   wr_seqs s=wr_seqs::type_id::create("s");
   s.n=n;
   s.en=en;
   s.start(wr_seqrh);
endtask

task do_read(int unsigned n,bit en=1);
   rd_seqs s=rd_seqs::type_id::create("s");
   s.n=n;
   s.en=en;
   s.start(rd_seqrh);
endtask

endclass

class fill_drain_sequence extends virtual_sequence;
`uvm_object_utils(fill_drain_sequence)

int unsigned n_wr=20;
int unsigned n_rd=30;

function new(string name="fill_drain_sequence");
   super.new(name);
endfunction

task body();
begin
   do_reset();
   do_write(n_wr,1);
   do_read(n_rd,1);
end
endtask
endclass

class simult_rw_sequence extends virtual_sequence;
`uvm_object_utils(simult_rw_sequence)

int unsigned n=40;

function new(string name="simult_rw_sequence");
   super.new(name);
endfunction

task body();
   begin
   do_reset();
   do_write(8);
   fork
      do_write(n);
      do_read(n);
   join
end
endtask
endclass

class mid_reset_sequence extends virtual_sequence;
`uvm_object_utils(mid_reset_sequence)

function new(string name="mid_reset_sequence");
   super.new(name);
endfunction

task body();
begin
   do_reset();
   do_write(8);
   do_reset();
   do_write(20);
   do_reset();
end
endtask
endclass
