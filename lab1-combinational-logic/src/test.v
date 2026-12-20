`timescale 1ns/1ps

module test;

reg [9:0] sw;
wire [6:0] hex0, hex1, hex2, hex3, hex4, hex5;
wire [9:0] ledr;

lab1 dut(
    .sw(sw),
    .hex0(hex0),
    .hex1(hex1),
    .hex2(hex2),
    .hex3(hex3),
    .hex4(hex4),
    .hex5(hex5),
    .ledr(ledr)
);

wire f1_inst1 = dut.y1;
wire f1_inst2 = dut.y2;
wire f2_inst1 = dut.y3;
wire f2_inst2 = dut.y4;
wire f3_inst1 = dut.y5;
wire f3_inst2 = dut.y6;

initial begin
    sw = 10'd0;
    repeat(1023) begin
        #1;
        sw = sw + 10'd1;
    end
end

endmodule
