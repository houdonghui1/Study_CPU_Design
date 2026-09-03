module zeroextend(input logic  [7:0]  a,
                  output logic [31:0] zeroimmext);

  assign zeroimmext = {24'b0, a};
endmodule
