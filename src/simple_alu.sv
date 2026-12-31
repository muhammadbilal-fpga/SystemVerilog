`timescale 1ns/1ps

module simple_alu (
    input  logic       clk,
    input  logic       reset_n,
    input  logic       valid_in,
    input  logic [7:0] a,
    input  logic [7:0] b,
    input  logic [1:0] operation,
    output logic       valid_out,
    output logic [7:0] result
);
    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            valid_out <= 1'b0;
            result    <= '0;
        end else begin
            valid_out <= valid_in;
            if (valid_in) begin
                case (operation)
                    2'b00: result <= a + b;
                    2'b01: result <= a - b;
                    2'b10: result <= a & b;
                    2'b11: result <= a | b;
                endcase
            end
        end
    end
endmodule
