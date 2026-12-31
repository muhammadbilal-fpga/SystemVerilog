`timescale 1ns/1ps

module simple_alu_tb;
    logic clk = 1'b0;
    logic reset_n = 1'b0;
    logic valid_in = 1'b0;
    logic [7:0] a = '0;
    logic [7:0] b = '0;
    logic [1:0] operation = '0;
    logic valid_out;
    logic [7:0] result;
    int unsigned checks = 0;
    int unsigned errors = 0;

    simple_alu dut (.*);
    always #5 clk = ~clk;

    function automatic logic [7:0] expected_result(
        input logic [7:0] lhs, rhs,
        input logic [1:0] op
    );
        case (op)
            2'b00: expected_result = lhs + rhs;
            2'b01: expected_result = lhs - rhs;
            2'b10: expected_result = lhs & rhs;
            2'b11: expected_result = lhs | rhs;
            default: expected_result = 'x;
        endcase
    endfunction

    task automatic run_test(
        input logic [7:0] lhs, rhs,
        input logic [1:0] op
    );
        logic [7:0] expected;
        expected = expected_result(lhs, rhs, op);
        @(negedge clk);
        a = lhs;
        b = rhs;
        operation = op;
        valid_in = 1'b1;
        // The next rising edge accepts the request; sample after it settles.
        @(negedge clk);
        valid_in = 1'b0;
        checks++;
        if (valid_out !== 1'b1 || result !== expected) begin
            errors++;
            $display("FAIL: op=%b a=%h b=%h valid=%b expected=%h actual=%h",
                     op, lhs, rhs, valid_out, expected, result);
        end
    endtask

    initial begin
        // Check asynchronous reset after giving the simulator time to settle.
        #1;
        checks++;
        if (valid_out !== 1'b0 || result !== 8'h00) begin
            errors++;
            $display("FAIL: reset did not clear the outputs");
        end
        repeat (2) @(negedge clk);
        reset_n = 1'b1;

        run_test(8'd12, 8'd5, 2'b00);
        run_test(8'd12, 8'd5, 2'b01);
        run_test(8'hA5, 8'h3C, 2'b10);
        run_test(8'hA5, 8'h3C, 2'b11);
        run_test(8'h00, 8'h00, 2'b00);
        run_test(8'hFF, 8'h01, 2'b00); // Addition wraps to 00.
        run_test(8'h00, 8'h01, 2'b01); // Subtraction wraps to FF.
        run_test(8'hFF, 8'h00, 2'b10);
        run_test(8'hFF, 8'h00, 2'b11);

        // With no request, valid_out must clear and the previous result holds.
        @(negedge clk);
        checks++;
        if (valid_out !== 1'b0 || result !== 8'hFF) begin
            errors++;
            $display("FAIL: idle cycle valid=%b result=%h", valid_out, result);
        end

        // Assert reset again after a nonzero result.
        reset_n = 1'b0;
        #1;
        checks++;
        if (valid_out !== 1'b0 || result !== 8'h00) begin
            errors++;
            $display("FAIL: reset did not clear the nonzero result");
        end

        if (errors == 0)
            $display("PASS: %0d checks completed", checks);
        else
            $fatal(1, "FAIL: %0d of %0d checks failed", errors, checks);
        $finish;
    end

    initial begin
        #10000;
        $fatal(1, "FAIL: simulation timed out");
    end
endmodule
