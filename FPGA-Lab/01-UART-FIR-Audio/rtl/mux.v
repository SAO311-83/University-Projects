module mux (
    input [7:0] Data_In0,
    input [7:0] Data_In1,
    input       Select,
    output [7:0] Mux_Out
);

    assign Mux_Out = Select ? Data_In1 : Data_In0;

endmodule
