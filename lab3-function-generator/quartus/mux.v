module mux(
	input wire [9:0] d0,
	input wire [9:0] d1,
	input sel,
	output wire [9:0] dout
);

assign dout = sel ? d1 : d0;

endmodule 