module register #(
	parameter WIDTH = 10
)
(
	input clk, nrst,
	input [WIDTH-1:0] data,
	output reg [WIDTH-1:0] q
);

always @(posedge clk or negedge nrst) begin
	if (!nrst) q <= {WIDTH{1'b0}};
	else q <= data;
	end
endmodule 