package fifo_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
`include "rst_agt_config.sv"
`include "wr_agt_config.sv"
`include "rd_agt_config.sv"
`include "rst_xtn.sv"
`include "rst_driver.sv"
`include "rst_monitor.sv"
`include "rst_agt.sv"
`include "rst_seqs.sv"
 `include "wr_xtn.sv"
typedef wr_xtn #(8) write_xtn;
 `include "wr_driver.sv"
 `include "wr_monitor.sv"
 `include "wr_seqs.sv"
 `include "wr_agt.sv"
 `include "rd_xtn.sv"
typedef rd_xtn #(8) read_xtn;
 `include "rd_driver.sv"
 `include "rd_monitor.sv"
 `include "rd_seqs.sv"
 `include "rd_agt.sv"
  `include "virtual_sequencer.sv"
  `include "fifo_scoreboard.sv"
typedef fifo_scoreboard #(8,16) scoreboard;
 `include "env_config.sv"
 `include "env.sv"
`include "virtual_sequence.sv"
`include "test_lib.sv"

endpackage
