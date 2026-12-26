`define DATA_WIDTH 8 //width of word
`define MEM_DEPTH 16  //no. of words
module fifo(
input reset, //reset
input wclk, //write clock
input rclk, //read clock
input rd_en, //read enable
input wr_en, //write enable
input [`DATA_WIDTH-1:0] wr_data, //write data
output reg full,//the fifo is full
output reg empty,//the fifo is empty
output reg overflow, //write is attempted when the fifo is already full, it becomes high.
output reg underflow, //read is attempted when the fifo is already empty, it becomes high.
output reg [`DATA_WIDTH-1:0] rd_data //read data
);
localparam PTR_WIDTH=$clog2(`MEM_DEPTH);
//Memory Register
reg [`DATA_WIDTH-1:0] mem [`MEM_DEPTH-1:0];// memory
//Address pointers
reg[PTR_WIDTH:0] wr_ptr; //write pointer
reg[PTR_WIDTH:0] rd_ptr; //read pointer
//status combinational logic
always @(*)
begin
   if(wr_ptr==rd_ptr)
      {empty,full}=2'b10;
   else if((wr_ptr[PTR_WIDTH-1:0]==rd_ptr[PTR_WIDTH-1:0])&&(wr_ptr[PTR_WIDTH] != rd_ptr[PTR_WIDTH]))
      {empty,full}=2'b01;
   else
      {empty,full}=2'b00;
end
//write logic
always@(posedge wclk or posedge reset)
begin
   if(reset)
   begin
      wr_ptr<={(PTR_WIDTH+1){1'b0}};
      overflow<=1'b0;
   end
   else
   begin
      overflow<=wr_en &&full;
      if(wr_en && !full)
      begin
         mem[wr_ptr[PTR_WIDTH-1:0]]<=wr_data;
         wr_ptr<=wr_ptr+1;
      end
   end
end

//read logic
always@(posedge rclk or posedge reset)
begin
   if(reset)
   begin
      rd_ptr<={(PTR_WIDTH+1){1'b0}};
      underflow<=1'b0;
      rd_data<={`DATA_WIDTH{1'b0}};
   end
   else 
   begin
      underflow<=rd_en && empty;
      if(rd_en && !empty)
      begin
         rd_data<=mem[rd_ptr[PTR_WIDTH-1:0]];
         rd_ptr<=rd_ptr+1;
      end
   end
end

endmodule

