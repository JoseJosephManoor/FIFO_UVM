class virtual_sequencer extends uvm_sequencer;
`uvm_component_utils(virtual_sequencer)
wr_sequencer wr_seqrh;
rd_sequencer rd_seqrh;
rst_sequencer rst_seqrh;
function new(string name="virtual_sequencer", uvm_component parent);
   super.new(name,parent);
endfunction
endclass
