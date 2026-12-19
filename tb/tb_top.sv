module tb_top;
import fifo_pkg::*;
import uvm_pkg::*;
//CLOCK GENERATION
//read clock
bit rclk;
//write clock
bit wclk;
always #5 wclk=~wclk; 
always #7 rclk=~rclk; 
//interface instatiation
//reset interface
rst_if reset_if();
//read interface
rd_if #(.DATA_WIDTH(8)) read_if(.rclk(rclk),.reset(reset_if.reset));
//write interface
wr_if #(.DATA_WIDTH(8)) write_if(.wclk(wclk),.reset(reset_if.reset));
//Fifo instantitation
fifo UUT(.reset(reset_if.reset),
.wclk(wclk),
.rclk(rclk),
.rd_en(read_if.rd_en),
.wr_en(write_if.wr_en),
.wr_data(write_if.wr_data),
.overflow(write_if.overflow),
.underflow(read_if.underflow),
.rd_data(read_if.rd_data),
.full(write_if.full),
.empty(read_if.empty)
);
initial 
begin
   //setting interfaces using uvm_config_db
   uvm_config_db #(virtual rst_if)::set(null,"*","rst_if",reset_if);
   uvm_config_db #(virtual wr_if)::set(null,"*","wr_if",write_if);
   uvm_config_db #(virtual rd_if)::set(null,"*","rd_if",read_if); 
   //run test
  // run_test("rst_agt_test");
     run_test();
end
endmodule



