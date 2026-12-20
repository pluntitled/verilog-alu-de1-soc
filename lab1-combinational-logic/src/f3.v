module f3(
    input [4:0] x,
    output y
);

assign y = ~(~x[0] & x[1] & x[3] | x[0] & ~(x[2] & x[4]));
endmodule
