class rd_driver extends uvm_driver #(read_xtn);
`uvm_component_utils(rd_driver)
virtual rd_if.DRV vif;
rd_agt_config m_cfg;
function new(string name="rd_driver", uvm_component parent);
   super.new(name,parent);
endfunction
function void build_phase(uvm_phase phase);
   super.build_phase(phase);
   if(!uvm_config_db#(rd_agt_config)::get(this,"","rd_agt_config",m_cfg))
      `uvm_fatal("RD_DRIVER","Cannot get config class from config_db")
endfunction
function void connect_phase(uvm_phase phase);
   vif=m_cfg.vif;
endfunction
task run_phase(uvm_phase phase);

  forever begin
      vif.drv_cb.rd_en<=0;
      seq_item_port.get_next_item(req);
      drive(req);
      seq_item_port.item_done();
   end
endtask 
task drive(read_xtn req);
   vif.drv_cb.rd_en<=req.rd_en;
   `uvm_info("RD_DRIVER",$sformatf("DRIVING:\n %s",req.sprint),UVM_MEDIUM)
    m_cfg.rd_drv_data++;
   @(vif.drv_cb);
endtask
function void report_phase(uvm_phase phase);
   `uvm_info(get_full_name(),$sformatf("Report: Data driver sent %0d transactionct",m_cfg.rd_drv_data),UVM_LOW)
endfunction
endclass
