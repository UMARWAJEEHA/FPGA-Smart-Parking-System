`timescale 1ns / 1ps
// Testbench for smart_parking_top (original ISim stimulus, ported to Icarus Verilog)
module tb_smart_parking;

reg reset;
reg clk;
reg ir0;
reg ir1;
reg ir2;
reg ir3;
reg sw_0;
reg sw_limit;

reg id;
reg RS232_DCE_RXD;

wire RS232_DCE_TXD;
wire [39:0] receive_data;
wire orng;
wire red;
wire green;
wire yellow;
wire [2:0] park_lot;
wire motor_cw;
wire motor_ccw;

smart_parking_top uut (
.reset(reset),
.clk(clk),
.ir0(ir0),
.ir1(ir1),
.ir2(ir2),
.ir3(ir3),
.sw_0(sw_0),
.sw_limit(sw_limit),
.id(id),

.RS232_DCE_RXD(RS232_DCE_RXD),
.RS232_DCE_TXD(RS232_DCE_TXD),
.receive_data(receive_data),
.orng(orng),
.red(red),
.green(green),
.yellow(yellow),
.park_lot(park_lot),
.motor_cw(motor_cw),
.motor_ccw(motor_ccw)
);

initial begin
$dumpfile("tb_smart_parking.vcd");
$dumpvars(0, tb_smart_parking);
// Initialize Inputs
reset = 0;
clk = 0;
ir0 = 1;
ir1 = 0;
ir2 = 1;
ir3 = 0;
sw_0 = 1;
sw_limit = 0;
id = 0;
RS232_DCE_RXD = 1;

#100;
reset = 1;

#1000;

ir0 = 0;
#30000;

RS232_DCE_RXD = 0; 

#52090; 
RS232_DCE_RXD = 0; 
#52090;
RS232_DCE_RXD = 1; 
#52090; 
RS232_DCE_RXD = 0; 
#52090;
RS232_DCE_RXD = 0; 
#52090; 
RS232_DCE_RXD = 1;
#52090; 
RS232_DCE_RXD = 0; 
#52090;
RS232_DCE_RXD = 0;
#52090; 

RS232_DCE_RXD = 0; 
#52090;
RS232_DCE_RXD = 1; 
#52090;
RS232_DCE_RXD = 1; 
#52090;
RS232_DCE_RXD = 0; 
#52090;
RS232_DCE_RXD = 0; 
#52090; 
RS232_DCE_RXD = 0; 
#52090;
RS232_DCE_RXD = 1;
#52090; 
RS232_DCE_RXD = 1; 
#52090; 
RS232_DCE_RXD = 0; 
#52090;
RS232_DCE_RXD = 0; 
#52090;
RS232_DCE_RXD = 0; 
#52090;
RS232_DCE_RXD = 0;
#52090;
RS232_DCE_RXD = 1;

#52090;
RS232_DCE_RXD = 1; 
#52090; 
RS232_DCE_RXD = 0;
#52090;
RS232_DCE_RXD = 0; 
#52090;
RS232_DCE_RXD = 1; 
#52090;
RS232_DCE_RXD = 1; 
#52090; 
RS232_DCE_RXD = 0; 
#52090; 
RS232_DCE_RXD = 1; 
#52090;
RS232_DCE_RXD = 0; 
#52090;
RS232_DCE_RXD = 0; 
#52090;
RS232_DCE_RXD = 0; 
#52090;
RS232_DCE_RXD = 0; 
#52090;
RS232_DCE_RXD =0; 
#52090;

RS232_DCE_RXD = 0;
#52090; 
RS232_DCE_RXD = 0; 
#52090; 
RS232_DCE_RXD = 0; 
#52090; 
RS232_DCE_RXD = 0; 
#52090;
RS232_DCE_RXD = 0;
#52090; 
RS232_DCE_RXD = 0; 
#52090; 
RS232_DCE_RXD = 0;
#52090; 
RS232_DCE_RXD = 0; 
#52090;

RS232_DCE_RXD = 1; 
#30000

sw_0 = 0;

#30000
sw_limit = 1;
#30000
ir0 = 1;
#30000
sw_0 = 1;
#30000
$display("Final state=S%0d  receive_data=%0d", uut.state, receive_data);
$finish;
end

always #10 clk = ~clk;   // 20 ns period = 50 MHz

endmodule
