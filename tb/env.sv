class env extends uvm_env;
`uvm_component_utils(env)
rst_agt reset_agt;
wr_agt write_agt;
rd_agt read_agt;
scoreboard sb;
virtual_sequencer v_seqrh;
env_config m_cfg;
function new(string name="env",  uvm_component parent);
   super.new(name,parent);
endfunction
function void build_phase(uvm_phase phase);
   super.build_phase(phase);
   if(!uvm_config_db #(env_config)::get(this,"","env_config",m_cfg))
      `uvm_fatal(get_type_name(),"cannot get the config class. Have u set it?")
   if(m_cfg.has_rst_agt)
   begin
       uvm_config_db #(rst_agt_config)::set(this,"*","rst_agt_config",m_cfg.rst_cfg);
       reset_agt=rst_agt::type_id::create("reset_agt", this);
   end
   if(m_cfg.has_wr_agt)
   begin
       uvm_config_db #(wr_agt_config)::set(this,"*","wr_agt_config",m_cfg.wr_cfg);
       write_agt=wr_agt::type_id::create("write_agt",this);
   end
   if(m_cfg.has_rd_agt)
   begin
      uvm_config_db #(rd_agt_config)::set(this,"*","rd_agt_config",m_cfg.rd_cfg);
      read_agt=rd_agt::type_id::create("read_agt",this);    
   end
   if(m_cfg.has_scoreboard)
   begin
     sb=scoreboard::type_id::create("sb",this);
   end
   if(m_cfg.has_virtual_sequencer)
     v_seqrh=virtual_sequencer::type_id::create("v_seqrh",this);
endfunction

function void connect_phase(uvm_phase phase);
   if(m_cfg.has_scoreboard)
   begin
      reset_agt.monh.ap.connect(sb.imp_rst);
      write_agt.monh.ap.connect(sb.imp_wr);
      read_agt.monh.ap.connect(sb.imp_rd);
   end
   if(m_cfg.has_virtual_sequencer)
   begin
      v_seqrh.wr_seqrh=write_agt.seqrh;
      v_seqrh.rd_seqrh=read_agt.seqrh;
      v_seqrh.rst_seqrh=reset_agt.seqrh;
   end
endfunction

endclass
