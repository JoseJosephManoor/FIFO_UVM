class rd_seqs extends uvm_sequence#(read_xtn);
 `uvm_object_utils(rd_seqs)
 int n;
 bit en;
 function new(string name="rd_seqs");
    super.new(name);
 endfunction
 task body();
    read_xtn req=read_xtn::type_id::create("req");
   repeat(n) 
   begin
   start_item(req);
   if(!req.randomize() with {rd_en==local::en;})
      `uvm_error(get_type_name(),"The transaction is not randomized");
   finish_item(req);
   end
 endtask
endclass
