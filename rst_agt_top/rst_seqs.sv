class rst_seqs extends uvm_sequence;
`uvm_object_utils(rst_seqs)
int unsigned hold=20;
int unsigned gap=0;
function new(string name="rst_seqs");
super.new(name);
endfunction

task body();
   rst_xtn req=rst_xtn::type_id::create("req");
   start_item(req);
   if(!req.randomize() with {hold==local::hold; gap==local::gap;})
      `uvm_error(get_type_name(),"Unable to randomize req acoording to the requiirements")
   finish_item(req);
endtask
endclass
