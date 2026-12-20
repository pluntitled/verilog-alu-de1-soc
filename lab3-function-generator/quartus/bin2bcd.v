module bin2bcd (

	input wire [29:0] bin,
	output wire [37:0] bcd
	
);

	reg [39:0] work_bcd;
	integer i, digit;
	 
	 always @(*) begin
		work_bcd = 40'd0;
		
		for (i = 29; i >= 0; i = i-1) begin
			for (digit = 0; digit < 10; digit = digit + 1) begin
				if (work_bcd[4*digit +: 4] >= 4'd5)
					work_bcd[4*digit +: 4] = work_bcd[4*digit +: 4] + 4'd3;
				else
					work_bcd[4*digit +: 4] = work_bcd[4*digit +: 4];
			end
			
			work_bcd = {work_bcd[38:0], bin[i]};
		end
	end
	
	assign bcd = work_bcd[37:0];
	
endmodule	