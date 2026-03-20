`timescale 1ns / 1ps

module tb_Top();

    // --- System Inputs ---
    reg reset;
    reg clk;
    reg [7:0] data;

    // --- System Outputs ---
    wire [15:0] result;
    wire error_flag;
    wire negative_flag;

    // --- Instantiate the Unit Under Test (UUT) ---
    Top uut (
        .reset(reset),
        .clk(clk),
        .data(data),
        .result(result),
        .error_flag(error_flag),
        .negative_flag(negative_flag)
    );

    // --- Clock Generation ---
    // Generate a clock with a 10ns period (100MHz frequency)
    always #5 clk = ~clk;

    // --- Task to send a single ASCII character ---
    task send_char(input [7:0] char);
        begin
            data = char;
            #10; // Hold the character data for exactly one clock cycle
            data = 8'h00; // Reset the data line to simulate releasing the key
            #10; // Wait for one more clock cycle before the next character
        end
    endtask

    // --- Task to automatically check the result ---
    task check_result(input [15:0] expected_val);
        begin
            // Use %d to print decimal numbers for readability
            if (result == expected_val) begin
                $display("  --> [PASS] Got expected result: %d", result);
            end else begin
                $display("  --> [FAIL] ERROR! Expected: %d, but got: %d", expected_val, result);
            end
        end
    endtask

    // --- Test Stimulus ---
    initial begin
        // Initialize values
        clk = 0;
        data = 8'h00;
        
        // Apply system reset
        reset = 1;
        #20; 
        reset = 0;
        #20;

        $display("=======================================");
        $display("        STARTING CALCULATION TESTS     ");
        $display("=======================================");

        // ------------------------------------------------
        // Test 1: Addition (12 + 34 = 46)
        // ------------------------------------------------
        $display("Test 1: 12 + 34");
        send_char("1");
        send_char("2");
        send_char("+");
        send_char("3");
        send_char("4");
        send_char("="); 
        
        #30; // Wait for the FSM to calculate and update the result
        check_result(16'd46); 

        // ------------------------------------------------
        // Test 2: Subtraction with a negative result (5 - 9 = -4)
        // According to the ALU design, the result should be 0 
        // and the negative flag should turn ON
        // ------------------------------------------------
        $display("Test 2: 5 - 9");
        send_char("5");
        send_char("-");
        send_char("9");
        send_char("=");
        
        #30;
        check_result(16'd0); // Expecting 0 based on the ALU design
        
        if (negative_flag === 1'b1)
            $display("  --> [PASS] Negative flag is ON as expected.");
        else
            $display("  --> [FAIL] Negative flag is OFF but should be ON!");

        // ------------------------------------------------
        // Test 3: Multiplication (10 * 3 = 30)
        // ------------------------------------------------
        $display("Test 3: 10 * 3");
        send_char("1");
        send_char("0");
        send_char("*");
        send_char("3");
        send_char("=");
        
        #30;
        check_result(16'd30);
        
        // ------------------------------------------------
        // Test 4: Error State - Multiplication overflow (300 * 300 = 90,000)
        // ------------------------------------------------
        $display("Test 4: 300 * 300 (Testing Error Flag)");
        send_char("3");
        send_char("0");
        send_char("0");
        send_char("*");
        send_char("3");
        send_char("0");
        send_char("0");
        send_char("=");
        
        #30; // Wait for the FSM state transition
        
        // Here we check the error flag instead of the numerical result
        if (error_flag === 1'b1)
            $display("  --> [PASS] Error flag is ON as expected (Overflow detected).");
        else
            $display("  --> [FAIL] Error flag is OFF but should be ON!");

        $display("=======================================");
        $display("             TESTS FINISHED            ");
        $display("=======================================");
        $finish; // Stop the simulation in ModelSim
    end

endmodule