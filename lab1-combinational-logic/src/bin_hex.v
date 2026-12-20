module bin_hex (
    input x,
    output [6:0] y
);

assign y = x ? 7'b1111001 : 7'b1000000;
endmodule
