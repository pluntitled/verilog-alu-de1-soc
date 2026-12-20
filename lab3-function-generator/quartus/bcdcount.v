module bcdcount #(
	parameter WIDTH = 10,
	parameter START = 0,
	parameter STOP = 10'b1000000000
)
(
	input nrst, clk,
	output reg [WIDTH-1:0] data
);

always @(posedge clk or negedge nrst) begin
	if (!nrst)
		data <= START;
	else if (data == STOP) data <= START;
		else data <= data + 1'b1;
end
endmodule 