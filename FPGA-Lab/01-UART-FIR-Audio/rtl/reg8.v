module reg8 (
    input          clk,      // Clock signal
    input          reset,    // Asynchronous reset
    input          load_en,  // Load Enable signal
    input  [7:0]   data_in,  // 8-bit data input
    output reg [7:0]   data_out  // 8-bit data output
);



    always @ (posedge clk or posedge reset) begin

        if (reset) begin
            data_out <= 8'h00;
        end

        else if (load_en) begin
            data_out <= data_in;
        end

        else begin
            data_out <= data_out;
        end
    end

endmodule
