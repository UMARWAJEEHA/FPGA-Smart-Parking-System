// Smart Parking Management System - top-level design
// Author: Wajeeha Umar
// Published: W. Umar, F. Alam, S. M. U. A. Shah, "Optimized Design of a Parking Management System
//            Using FPGA", ICOSST 2014, IEEE, pp. 192-196. doi:10.1109/ICOSST.2014.7029343
// Target: Xilinx Spartan-3E, 50 MHz clock
// Contains: (1) parking-control FSM (S0-S8), (2) RS-232 UART receiver (40-bit RFID frame)
// Outputs to LEDs/motor are active-low (1 = off).

module smart_parking_top(
input reset,
input clk,
input ir0,
input ir1,
input ir2,
input ir3,
input sw_0,
input sw_limit,
input id,
input RS232_DCE_RXD,
output RS232_DCE_TXD,
output [39:0] receive_data,
output reg orng,
output reg red,
output reg green,
output reg yellow,
output reg [2:0] park_lot,
output reg motor_cw,
output reg motor_ccw
);

parameter rcv_bit_per = 2604; 
parameter half_rcv_bit_per = 1302; 


parameter ready = 2'b00;
parameter start_bit = 2'b01;
parameter data_bits = 2'b10;
parameter stop_bit = 2'b11;

reg [12:0] counter, n_counter;
reg [5:0] data_bit_count, n_data_bit_count;
reg [39:0] rcv_sr, n_rcv_sr;
reg [1:0] p_state, n_state;

assign RS232_DCE_TXD = RS232_DCE_RXD;
assign receive_data = rcv_sr;

wire space;
assign space =(ir1+ir2+ir3);
reg [3:0] state;
parameter [3:0]
STATE_S0=4'b0000,
STATE_S1=4'b0001,
STATE_S2=4'b0010,
STATE_S3=4'b0011,
STATE_S4=4'b0100,
STATE_S5=4'b0101,

STATE_S6=4'b0110,
STATE_S7=4'b0111,
STATE_S8=4'b1000;

always @ (posedge clk or negedge reset)
if (!reset)
state <=STATE_S0;

else
begin
case(state)
STATE_S0:
begin
if (ir0==1)
state <=STATE_S0;
else if (ir0==0)
state <=STATE_S1;
end

STATE_S1:
begin
if (receive_data==93872916)
state <=STATE_S1;
else if (receive_data==93872914)
state <=STATE_S2;

else if (receive_data==93872915)
state <=STATE_S3;
/*else if (id==10)
state <=STATE_S2;*/
end
STATE_S2:
begin
if (ir0==1)
state <=STATE_S0;
else if (ir0==0)
state <=STATE_S2;
end

STATE_S3:
begin
if (space==0) 
state <=STATE_S4;
else if (space==1) 
state <=STATE_S5;
end

STATE_S4:
begin
if (ir0==0)
state <=STATE_S4;

else if (ir0==1)
state <=STATE_S0;
end

STATE_S5:
begin
if (sw_0==1) 
state <=STATE_S6;
else if (sw_0==0) 
state <=STATE_S5;
end

STATE_S6:
begin
if (sw_limit==1)
state <=STATE_S7;
else if (sw_limit==0)
state <=STATE_S6;
end

STATE_S7:
begin
if (ir0==1)
state <=STATE_S8;
else if (ir0==0)

state <=STATE_S7;
end

STATE_S8:
begin
if (sw_0==0)
state <=STATE_S8;
else if (sw_0==1)
state <=STATE_S0;
end
endcase
end

always @(state)
begin

case (state)
STATE_S0:
begin
orng<=1;
red<=1;
green<=1;
yellow<=1;
park_lot[0]<=1;
park_lot[1]<=1;

park_lot[2]<=1;
motor_cw<=1;
motor_ccw<=1;

end

STATE_S1:
begin
orng<=0;
red<=1;
green<=1;
yellow<=1;
park_lot[0]<=1;
park_lot[1]<=1;
park_lot[2]<=1;
motor_cw<=1;
motor_ccw<=1;
end

STATE_S2:
begin
orng<=1;
red<=0;
green<=1;
yellow<=1;

motor_cw<=1;
motor_ccw<=1;
end

STATE_S3:
begin
orng<=1;
red<=1;
green<=~space;
yellow<=1;
park_lot[0]<=1;
park_lot[1]<=1;
park_lot[2]<=1;
motor_cw<=1;
motor_ccw<=1;
end

STATE_S4:
begin
green<=1;
red<=1;
orng<=1;
yellow<=0;
park_lot[0]<=ir1;
park_lot[1]<=ir2;

park_lot[2]<=ir3;
motor_cw<=1;
motor_ccw<=1;
end

STATE_S5:
begin
green<=0;
red<=1;
orng<=1;
yellow<=1;
park_lot[0]<=ir1;
park_lot[1]<=ir2;
park_lot[2]<=ir3;
motor_cw<=1;
motor_ccw<=1;
end

STATE_S6:
begin
motor_cw<=0;
motor_ccw<=1;
end

STATE_S7:

begin
motor_cw<=1;
motor_ccw<=1;
end

STATE_S8:
begin
motor_cw<=1;
motor_ccw<=0;
end

endcase
end

always @(p_state, RS232_DCE_RXD, counter, data_bit_count) begin
n_rcv_sr <= rcv_sr;
n_counter <= counter;
n_state <= p_state;
n_data_bit_count <= data_bit_count;

case (p_state)

ready: begin
if(RS232_DCE_RXD == 0) begin
n_state <= start_bit;

n_counter <= counter + 1;
end
else begin
n_state <= ready;
n_counter <= 0;
n_data_bit_count <= 0;
end
end

start_bit: begin

if(counter == half_rcv_bit_per) begin
n_state <= data_bits;
n_data_bit_count <= data_bit_count + 1;
n_counter <= 0;
end
else begin
n_state <= start_bit;
n_counter <= counter + 1;
end
end

data_bits: begin
if(counter == rcv_bit_per) begin
//n_rcv_sr <= {rcv_sr[6:0], RS232_DCE_RXD};

n_rcv_sr <= {RS232_DCE_RXD,rcv_sr[39:1]};
n_data_bit_count <= data_bit_count + 1;
n_counter <= 0;
if(data_bit_count == 40)
n_state <= stop_bit;
end
else
n_counter <= counter + 1;
end

stop_bit: begin
n_counter <= counter + 1;
if(counter == rcv_bit_per) 
n_state <= ready;
end
endcase
end 


always @(posedge clk) begin
if(reset == 0) begin
p_state <= ready;
rcv_sr <= 0;
counter <= 0;
data_bit_count <= 0;

end
else begin
p_state <= n_state;
rcv_sr <= n_rcv_sr;
counter <= n_counter;
data_bit_count <= n_data_bit_count;
end
end

endmodule
