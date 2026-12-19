`uvm_analysis_imp_decl(_wr)
`uvm_analysis_imp_decl(_rd)
`uvm_analysis_imp_decl(_rst)

class fifo_scoreboard #(DATA_WIDTH=8, MEM_DEPTH=16) extends uvm_scoreboard;
`uvm_component_param_utils(fifo_scoreboard#(DATA_WIDTH,MEM_DEPTH))
uvm_analysis_imp_wr #(write_xtn, fifo_scoreboard) imp_wr;
uvm_analysis_imp_rd #(read_xtn, fifo_scoreboard) imp_rd;
uvm_analysis_imp_rst #(rst_xtn, fifo_scoreboard) imp_rst;
bit rst;
int ref_model[$];
bit[DATA_WIDTH-1:0]exp_rd_data;
bit rd_past;
int rst_fail, data_pass,data_fail,flag_fail,rst_pass;
bit exp_underflow,exp_overflow;
//coverage data
int unsigned occ;
logic [DATA_WIDTH-1:0] c_rd_data,c_wr_data;
logic c_wr_en, c_rd_en,c_overflow,c_underflow,c_full,c_empty;

covergroup cg_wr;
   option.per_instance=1;
   wr_occ:coverpoint occ{bins empty={0};
                         bins quarter={[1:(MEM_DEPTH/4)]};
                         bins almost={[MEM_DEPTH/4+1:MEM_DEPTH-1]};
                         bins full={MEM_DEPTH};
                         }
   wr_wr_en:coverpoint c_wr_en{bins enabled={1};
                               bins disabled={0};
                               }
   wr_full:coverpoint c_full{bins full={1};
                             bins not_full={0};
                            }
   wr_overflow:coverpoint c_overflow{bins overfull={1};
                                     bins not_overfull={0};
                                    }
   wr_wr_data:coverpoint c_wr_data{bins one_third={[0 : (2**DATA_WIDTH-1)/3]};
                                   bins two_third={[((2**DATA_WIDTH-1)/3+1) : 2*(2**DATA_WIDTH-1)/3]};
                                   bins other={[(2*(2**DATA_WIDTH-1)/3+1): (2**DATA_WIDTH-1)]};
                                   }
   xw_en_full:cross wr_wr_en, wr_full;
   xw_en_occ:cross wr_wr_en, wr_occ; 
endgroup

covergroup cg_rd;
   option.per_instance=1;
   rd_occ:coverpoint occ{bins empty={0};
                         bins quarter={[1:MEM_DEPTH/4]};
                         bins almost={[MEM_DEPTH/4+1:MEM_DEPTH-1]};
                         bins full={MEM_DEPTH};
                        }
   rd_rd_en:coverpoint c_rd_en{bins enabled={1};
                               bins disabled={0};
                               }
   rd_empty:coverpoint c_empty{bins empty={1};
                               bins not_empty={0};
                               }  
   rd_underflow:coverpoint c_underflow{bins underfull={1};
                                       bins not_underfull={0};
                                       } 
   rd_rd_data:coverpoint c_rd_data{bins one_third={[0 : (2**DATA_WIDTH-1)/3]};
                                   bins two_third={[((2**DATA_WIDTH-1)/3+1) : 2*(2**DATA_WIDTH-1)/3]};
                                   bins other={[(2*(2**DATA_WIDTH-1)/3+1): (2**DATA_WIDTH-1)]};
                                   }
   xr_en_empty:cross rd_rd_en,rd_empty;
   xr_en_occ:cross rd_rd_en,rd_occ;
endgroup

covergroup cg_rst;
   option.per_instance=1;
   rst_occ:coverpoint occ{bins empty={0};
                          bins partial={[1:MEM_DEPTH-1]};
                          bins full={MEM_DEPTH};
                          }
endgroup

function new(string name="fifo_scoreboard", uvm_component parent);
   super.new(name,parent);
   imp_wr=new("imp_wr",this);
   imp_rd=new("imp_rd",this);
   imp_rst=new("imp_rst",this);
   cg_wr=new();
   cg_rd=new();
   cg_rst=new();
endfunction

function void write_rst(rst_xtn xtn);
   rst=xtn.rst_assert;
   if(xtn.rst_assert)
   begin
      occ=ref_model.size();
      cg_rst.sample();
      ref_model.delete();
      exp_overflow=0;
      exp_underflow=0;
      rd_past=0;
   end
endfunction

function void write_wr(write_xtn xtn);
   if(rst)
   begin
      if(xtn.overflow || xtn.full)
      begin
         `uvm_error(get_type_name(),$sformatf("Reset not working, Data: %s",xtn.sprint))
          rst_fail++;
      end
      else
      begin
         `uvm_info(get_type_name(),"Reset is working",UVM_MEDIUM)
          rst_pass++;
      end
   end
   else
   begin
      if(exp_overflow!==xtn.overflow)
      begin
         flag_fail++;
         `uvm_error(get_type_name(),$sformatf("Overflow flag not working, expected overflow:%0d, actual overflow:%0d",exp_overflow,xtn.overflow))   
      end
      if((xtn.full&&(ref_model.size<MEM_DEPTH-1))||(!xtn.full&&(ref_model.size>=MEM_DEPTH)))      
      begin
         flag_fail++;
         `uvm_error(get_type_name(),$sformatf("full flag not working, actual full flag:%0d, size of reference model queue:%0d",xtn.full,ref_model.size))
      end
      c_overflow=xtn.overflow;
      c_full=xtn.full;
      c_wr_data=xtn.wr_data;
      c_wr_en=xtn.wr_en;
      occ=ref_model.size();
      cg_wr.sample;
      if(xtn.wr_en && !xtn.full)
      begin
         ref_model.push_back(xtn.wr_data);
      end
      exp_overflow=xtn.wr_en && xtn.full;
   end
endfunction

function void write_rd(read_xtn xtn);
   if(rst)
   begin
      if(!xtn.empty || xtn.underflow)
      begin
         `uvm_error(get_type_name(),$sformatf("Reset is not working, data: %s",xtn.sprint))
          rst_fail++;
      end
      else
      begin
         `uvm_info(get_type_name(),"Reset is working",UVM_MEDIUM)
          rst_pass++;
      end
   end
   else
   begin
      if(rd_past)
      begin
         if(xtn.rd_data===exp_rd_data)
         begin
            data_pass++;
            `uvm_info(get_type_name(),"data matched",UVM_MEDIUM)
         end
         else
         begin
            data_fail++;
            `uvm_error(get_type_name(),$sformatf("Data mismatch, expected read data:%0b, actual read data:%0b",exp_rd_data,xtn.rd_data))
         end
         rd_past=0;
      end
      if(exp_underflow!==xtn.underflow)
      begin
         flag_fail++;
         `uvm_error(get_type_name(),$sformatf("Underflow flag not working, expected underflow: %0d, actual underflow: %0d",exp_underflow,xtn.underflow))
      end
      if((xtn.empty && (ref_model.size()>1))||(!xtn.empty && (ref_model.size==0)))
      begin
         flag_fail++;
         `uvm_error(get_type_name(),$sformatf("empty flag not working actual empty:%0d, size of reference model: %0d",xtn.empty,ref_model.size()))
      end
      occ=ref_model.size();
      c_empty=xtn.empty;
      c_rd_en=xtn.rd_en;
      c_rd_data=xtn.rd_data;
      c_underflow=xtn.underflow;
      cg_rd.sample();     
      if(xtn.rd_en && !xtn.empty)
      begin
         exp_rd_data=ref_model.pop_front();
         rd_past=1;         
      end
      exp_underflow=xtn.rd_en && xtn.empty;
   end
endfunction

function void report_phase(uvm_phase phase);
   `uvm_info(get_type_name(),$sformatf("Flag fail: %0d, Rst pass: %0d, rst fail: %0d, data pass: %0d, data fail: %0d", flag_fail,rst_pass,rst_fail,data_pass,data_fail),UVM_LOW)
   `uvm_info(get_type_name(),$sformatf("Report:Write coverage:%0.2f, Read Coverage: %0.2f, Reset Coverage: %0.2f",cg_wr.get_inst_coverage(),cg_rd.get_inst_coverage(),cg_rst.get_inst_coverage()),UVM_NONE)
endfunction
endclass
