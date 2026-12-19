class wr_driver extends uvm_driver #(write_xtn);
`uvm_component_utils(wr_driver)
virtual wr_if.DRV vif;
wr_agt_config m_cfg;
function new(string name="wr_driver", uvm_component parent);
   super.new(name,parent);
endfunction
function void build_phase(uvm_phase phase);
   super.build_phase(phase);
   if(!uvm_config_db#(wr_agt_config)::get(this,"","wr_agt_config",m_cfg))
      `uvm_fatal("WR_DRIVER","Cannot get config class from config_db")
endfunction
function void connect_phase(uvm_phase phase);
   vif=m_cfg.vif;
endfunction
task run_phase(uvm_phase phase);
   forever 
   begin
      vif.drv_cb.wr_en<=0;
      vif.drv_cb.wr_data<=0;
      seq_item_port.get_next_item(req);
      drive(req);
      seq_item_port.item_done();
   end
endtask 
task drive(write_xtn req);
   vif.drv_cb.wr_en<=req.wr_en;
   vif.drv_cb.wr_data<=req.wr_data;
   `uvm_info("WR_DRIVER",$sformatf("DRIVING:\n %s",req.sprint),UVM_MEDIUM)
    m_cfg.wr_drv_data++;
   @(vif.drv_cb);
endtask
function void report_phase(uvm_phase phase);
   `uvm_info(get_full_name(),$sformatf("Report: Write driver sent %0d transactions",m_cfg.wr_drv_data),UVM_LOW)
endfunction
endclass

