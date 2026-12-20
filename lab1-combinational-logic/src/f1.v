module f1(
    input [4:0] x,
    output y
);

assign y = ~(~(x[0] & x[3] & x[4]) | x[1] & x[2]);
endmodule
