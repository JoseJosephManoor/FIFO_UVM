class base_test extends uvm_test;
`uvm_component_utils(base_test)
env envh;
env_config m_cfg;
virtual_sequence v_seq;
wr_agt_config wr_cfg;
rd_agt_config rd_cfg;
rst_agt_config rst_cfg;
int has_rst_agt=1;
int has_wr_agt=1;
int has_rd_agt=1;
int has_scoreboard=1;

function new(string name="base_test", uvm_component parent);
   super.new(name,parent);
endfunction


function void config_uvm();
   if(has_rst_agt)
   begin
      rst_cfg=rst_agt_config::type_id::create("rst_cfg");
      if(!uvm_config_db #(virtual rst_if)::get(this,"","rst_if",rst_cfg.vif))
          `uvm_fatal(get_type_name(),"cannot get() interface vif from uvm_config_db. Have u set it?")
      rst_cfg.is_active=UVM_ACTIVE;
      m_cfg.rst_cfg=rst_cfg;
   end
   
   if(has_wr_agt)
   begin
      wr_cfg=wr_agt_config::type_id::create("wr_cfg");
      if(!uvm_config_db #(virtual wr_if)::get(this,"","wr_if",wr_cfg.vif))
          `uvm_fatal(get_type_name(),"cannot get() interface vif from uvm_config_db. Have u set it?")
      wr_cfg.is_active=UVM_ACTIVE;
      m_cfg.wr_cfg=wr_cfg;
   end
   
   if(has_rd_agt)
   begin
      rd_cfg=rd_agt_config::type_id::create("rd_cfg");
      if(!uvm_config_db #(virtual rd_if)::get(this,"","rd_if",rd_cfg.vif))
          `uvm_fatal(get_type_name(),"cannot get() interface vif from uvm_config_db. Have u set it?")
      rd_cfg.is_active=UVM_ACTIVE;
      m_cfg.rd_cfg=rd_cfg;
   end
   m_cfg.has_rst_agt=has_rst_agt;
   m_cfg.has_wr_agt=has_wr_agt;
   m_cfg.has_rd_agt=has_rd_agt;
   m_cfg.has_scoreboard=has_scoreboard;
endfunction

function void build_phase(uvm_phase phase);
   super.build_phase(phase);
   m_cfg=env_config::type_id::create("m_cfg");
   config_uvm();
   uvm_config_db#(env_config)::set(this,"*","env_config",m_cfg);
   envh=env::type_id::create("envh",this);
endfunction

function void end_of_elaboration_phase(uvm_phase phase);
   uvm_top.print_topology;
  // uvm_top.set_report_verbosity_level_hier(UVM_LOW);
endfunction

virtual function void make_seq();
    v_seq=virtual_sequence::type_id::create("v_seq");
endfunction

task run_phase(uvm_phase phase);
   make_seq();
   phase.raise_objection(this);
   v_seq.start(envh.v_seqrh);
   #100;
   phase.drop_objection(this);
endtask
endclass

class fill_drain_test extends base_test;
`uvm_component_utils(fill_drain_test)
function new(string name="fill_drain_test",uvm_component parent);
   super.new(name,parent);
endfunction

function void make_seq();
   v_seq=fill_drain_sequence::type_id::create("v_seq");
endfunction
endclass

class simult_rw_test extends base_test;
`uvm_component_utils(simult_rw_test)
function new(string name="simult_rw_test",uvm_component parent);
   super.new(name,parent);
endfunction

function void make_seq();
   v_seq=simult_rw_sequence::type_id::create("v_seq");
endfunction
endclass

class mid_reset_test extends base_test;
`uvm_component_utils(mid_reset_test)
function new(string name="mid_reset_test",uvm_component parent);
   super.new(name,parent);
endfunction

function void make_seq();
   v_seq=mid_reset_sequence::type_id::create("v_seq");
endfunction
endclass


