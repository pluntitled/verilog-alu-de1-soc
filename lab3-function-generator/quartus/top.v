module top
(
	input clk_top, nrst_top,
	output wire [9:0] data_out
	
);
	
	wire clk_wire;
	
	wire [9:0] counter_data;
	wire [31:0] float_result;
	wire [31:0] register_q;
	wire [31:0] func_result;
	wire [31:0] register1_q;
	wire [9:0] fixed_result;

	clk_div clkdiv(
		.clk_in(clk_top),
		.nrst(nrst_top),
		.clk_out(clk_wire)
);
	
	bcdcount counter(
		.nrst(nrst_top),
		.clk(clk_wire),
		.data(counter_data)
);
	
	fixed_float fixed_float(
		.clock(clk_top),
		.dataa(counter_data),
		.result(float_result)
);

	register #(.WIDTH(32)) u_reg0(
		.clk(clk_wire),
		.nrst(nrst_top),
		.data(float_result),
		.q(register_q)
);

	atan func(
		.clock(clk_top),
		.data(register_q),
		.result(func_result)
);

	register #(.WIDTH(32)) u_reg1(
		.clk(clk_wire),
		.nrst(nrst_top),
		.data(func_result),
		.q(register1_q)
);

	float_fixed float_fixed(
		.clock(clk_top),
		.dataa(register1_q),
		.result(fixed_result)
);

	register #(.WIDTH(10)) u_reg2(
		.clk(clk_wire),
		.nrst(nrst_top),
		.data(fixed_result),
		.q(data_out)
);

endmodule 