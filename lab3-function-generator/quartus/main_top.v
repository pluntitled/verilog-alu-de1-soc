module main_top(
	input clock_50,
	input key0,
	input wire [9:0] sw,
	input key1,
	output ledr0,
	output wire [6:0] hex0, hex1, hex2, hex3, hex4, hex5
);

wire clk_slow;
wire [9:0] reg1_q, mux_dout, float_res, reg4_q;
wire [31:0] fixed_res, reg2_q, atan_res, reg3_q;
wire [2:0] cast_num;
wire [29:0] cast_radix, reg5_q;

wire [37:0] out_b2b;

clk_div #(.DIV(32)) u_clk_div (
	.clk_in(clock_50),
	.nrst(key0),
	.clk_out(clk_slow)
);

register #(.WIDTH(10)) u_reg1 (
	.clk(clk_slow),
	.nrst(key0),
	.data(sw[9:0]),
	.q(reg1_q)
);

fixed_float u_fixed_float (
	.clock(clock_50),
	.dataa(reg1_q),
	.result(fixed_res)
);

mux u_mux (
	.d0(reg4_q),
	.d1(reg1_q),
	.sel(key1),
	.dout(mux_dout)
);

register #(.WIDTH(32)) u_reg2 (
	.clk(clk_slow),
	.nrst(key0),
	.data(fixed_res),
	.q(reg2_q)
);

atan u_atan (
	.clock(clock_50),
	.data(reg2_q),
	.result(atan_res)
);

cast u_cast (
	.clk(clock_50),
	.x(mux_dout),
	.sign(ledr0),
	.num(cast_num),
	.radix(cast_radix)
);

register #(.WIDTH(32)) u_reg3 (
	.clk(clk_slow),
	.nrst(key0),
	.data(atan_res),
	.q(reg3_q)
);

float_fixed u_float_fixed (
	.clock(clock_50),
	.dataa(reg3_q),
	.result(float_res)
);

register #(.WIDTH(10)) u_reg4 (
	.clk(clk_slow),
	.nrst(key0),
	.data(float_res),
	.q(reg4_q)
);

register #(.WIDTH(30)) u_reg5 (
	.clk(clk_slow),
	.nrst(key0),
	.data(cast_radix),
	.q(reg5_q)
);

bin2bcd u_bin2bcd (
	.bin(reg5_q),
	.bcd(out_b2b)
);

bcd2sev bcd2sev_0 (
	.bcd(out_b2b[19:16]),
	.hex(hex0)
);

bcd2sev bcd2sev_1 (
	.bcd(out_b2b[23:20]),
	.hex(hex1)
);

bcd2sev bcd2sev_2 (
	.bcd(out_b2b[27:24]),
	.hex(hex2)
);

bcd2sev bcd2sev_3 (
	.bcd(out_b2b[31:28]),
	.hex(hex3)
);

bcd2sev bcd2sev_4 (
	.bcd(out_b2b[35:32]),
	.hex(hex4)
);

bcd2sev bcd2sev_5 (
	.bcd(cast_num),
	.hex(hex5)
);

endmodule 