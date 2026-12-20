module cast(
	input clk,
	input [9:0] x,
	output reg [29:0] radix = 0,
	output [2:0] num,
	output sign
);

wire [9:0] t = x[9] ? ~x + 10'd1 : x;

assign sign = x[9];
assign num = t[9:7];

reg [9:0] x_temp = 0;
reg [29:0] dec = 0;
reg [6:0] flag = 0;

always @(posedge clk) begin
	if (t != x_temp) begin
		radix <= 0;
		x_temp <= t;
		dec <= 30'd1000000000;
		flag <= 1'b1 << 6;
	end
	else begin
		if (x_temp & flag) 
			radix <= radix + (dec >> 1);
		dec <= dec >> 1;
		flag <= flag >> 1;
	end
end
endmodule 