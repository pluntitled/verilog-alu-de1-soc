`timescale 1ns/1ps

module test;
	reg clk;
	reg nrst;
	wire [9:0] data_out;
	

	top dut (
		.clk_top(clk),
		.nrst_top(nrst),
		.data_out(data_out)
	);
	
	initial begin
		clk = 1'b0;
		
		repeat (100000) begin
			#10 clk = 1'b1;
			#10 clk = 1'b0;
		end
	end
	
	initial begin
		nrst = 1'b1;
		#1 nrst = 1'b0;
		#24 nrst = 1'b1;
	end
	
endmodule 