//interface for write agent
interface wr_if#(parameter DATA_WIDTH=8)(
input logic wclk,
input logic reset);
//signal list
logic overflow;
logic[DATA_WIDTH-1:0] wr_data;
logic full;
logic wr_en;
//clocking block for driver
clocking drv_cb @(posedge wclk);
   default input #1step output #1;
   input reset;
   output wr_data;
   output wr_en;
endclocking
//clocking block for monitor
clocking mon_cb @(posedge wclk);
   default input #1step output #1;
   input reset, overflow, wr_data, wr_en,full;
endclocking
initial 
begin
   wr_en=0;
   wr_data=0;
end
//modports for driver and monitor
modport DRV(clocking drv_cb);
modport MON(clocking mon_cb);

//Assertions
property overflow_appt;
   @(posedge wclk) disable iff (reset) overflow ==  $past(wr_en && full , 1);
endproperty

property flag_rst_appt;
   @(posedge wclk) reset |-> (!overflow && !full);
endproperty

a_overflow: assert property(overflow_appt)
            else $error("Overflow flag is not working");


a_flag_rst: assert property(flag_rst_appt)
            else $error("Flags not working");


//coverage

property overflow_cppt;
  @(posedge wclk) disable iff(reset) overflow;
endproperty 

property full_cppt;
  @(posedge wclk) disable iff(reset) full;
endproperty

c_overflow: cover property(overflow_cppt);
c_full: cover property(full_cppt);
endinterface



