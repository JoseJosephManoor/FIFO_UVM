//interface for read agent
interface rd_if#(parameter DATA_WIDTH=8) (input logic rclk,input logic reset);
//signals list for read agent
logic rd_en;
logic underflow;
logic empty;
logic[DATA_WIDTH-1:0] rd_data;
//Clocking block for driver
clocking drv_cb @(posedge rclk);
   default input #1step output #1;
   input reset;
   output rd_en;
endclocking
//clocking block for monitor
clocking mon_cb @(posedge rclk);
   default input #1step output #1;
   input reset, rd_en, underflow, rd_data, empty;
endclocking
initial rd_en=0;


//Modports for driver and monitor respectively
modport DRV(clocking drv_cb);
modport MON(clocking mon_cb);

//Assertions
property underflow_appt;
   @(posedge rclk) disable iff (reset) underflow ==  $past(rd_en && empty , 1);
endproperty

property flag_rst_appt;
   @(posedge rclk) reset |-> (!underflow && empty);
endproperty

a_overflow: assert property(underflow_appt)
            else $error("underflow flag is not working");


a_flag_rst: assert property(flag_rst_appt)
            else $error("Flags not working");


//coverage

property underflow_cppt;
  @(posedge rclk) disable iff(reset) underflow;
endproperty 

property empty_cppt;
  @(posedge rclk) disable iff(reset) empty;
endproperty

c_underflow: cover property(underflow_cppt);
c_empty: cover property(empty_cppt);

endinterface


