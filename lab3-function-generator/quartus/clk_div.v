module clk_div #(
	parameter DIV = 32,
	parameter WIDTH = $clog2(DIV)
)
(
	input clk_in, nrst,
	output clk_out
);

reg [WIDTH-1:0] data;

always @(posedge clk_in or negedge nrst) begin
	if (!nrst) data <= {WIDTH{1'b0}};
	else if (data == DIV - 1) data <= {WIDTH{1'b0}};
	else data <= data + 1'b1;
end

assign clk_out = data == 1'd0;

endmodule 