class wr_seqs extends uvm_sequence #(write_xtn);
 `uvm_object_utils(wr_seqs)
 int n=1;
 bit en=1;
 function new(string name="wr_seqs");
    super.new(name);
 endfunction
 task body();
    repeat(n)
    begin
       write_xtn req=write_xtn::type_id::create("req");
       start_item(req);
       if(!req.randomize() with {wr_en==en;})
          `uvm_error(get_type_name(),"Unable to randomize data ")
       finish_item(req);
       end
 endtask
endclass
