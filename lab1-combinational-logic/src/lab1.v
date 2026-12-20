module lab1 (
    input [9:0] sw,
    output [6:0] hex0, hex1, hex2, hex3, hex4, hex5,
    output [9:0] ledr
);

wire y1, y2, y3, y4, y5, y6;


f1 f1_inst1 (
    .x(sw[4:0]),
    .y(y1)
);

f1 f1_isnt2 (
    .x(sw[9:5]),
    .y(y2)
);


f2 f2_inst1 (
    .x(sw[4:0]),
    .y(y3)
);

f2 f2_isnt2 (
    .x(sw[9:5]),
    .y(y4)
);

f3 f3_inst1 (
    .x(sw[4:0]),
    .y(y5)
);

f3 f3_isnt2 (
    .x(sw[9:5]),
    .y(y6)
);

bin_hex bin_hex0_inst1 (
    .x(y1),
    .y(hex0)
);

bin_hex bin_hex1_inst2 (
    .x(y2),
    .y(hex1)
);

bin_hex bin_hex2_inst1 (
    .x(y3),
    .y(hex2)
);

bin_hex bin_hex3_inst2 (
    .x(y4),
    .y(hex3)
);

bin_hex bin_hex4_inst1 (
    .x(y5),
    .y(hex4)
);

bin_hex bin_hex5_inst2 (
    .x(y6),
    .y(hex5)
);

assign ledr = sw;
endmodule
