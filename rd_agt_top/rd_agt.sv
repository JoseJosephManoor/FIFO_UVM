typedef uvm_sequencer #(read_xtn) rd_sequencer;
class rd_agt extends uvm_agent;
   `uvm_component_utils(rd_agt)
   rd_sequencer seqrh;
   rd_monitor monh;
   rd_driver drvh;
   rd_agt_config m_cfg;
   function new(string name="rd_agt",uvm_component parent);
      super.new(name,parent);
   endfunction
   function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      if(!uvm_config_db #(rd_agt_config)::get(this,"*","rd_agt_config",m_cfg))
         `uvm_fatal(get_type_name,"Couldnt get config class. have u set it") 
      monh=rd_monitor::type_id::create("monh",this);
      if(m_cfg.is_active)
      begin
         drvh=rd_driver::type_id::create("drvh",this);
         seqrh=rd_sequencer::type_id::create("seqrh",this);
      end
   endfunction
   function void connect_phase(uvm_phase phase);
      if(m_cfg.is_active)
      begin
         drvh.seq_item_port.connect(seqrh.seq_item_export);
      end
   endfunction
endclass


