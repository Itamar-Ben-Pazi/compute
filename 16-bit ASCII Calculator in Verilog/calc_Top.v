module Top(
    // System inputs
    input wire reset,         // Synchronous system reset
    input wire clk,           // System clock
    input wire [7:0] data,    // 8-bit ASCII input from the user (keyboard/UART)
    
    // System outputs
    output wire [15:0] result, // 16-bit final calculation result
    output wire error_flag,
    output wire negative_flag
);

// --- Internal wires connecting the FSM and the Datapath ---
wire enter;
wire is_num;
wire is_operator;
wire overflow;
wire ena_n1;
wire ena_n2;
wire ena_op;
wire num_2;
wire another1;
wire another2;
wire finish;
wire on_error;

// --- Internal wires routing the Datapath registers ---
wire [15:0] A;  // Accumulator / First operand
wire [15:0] B;  // Second operand
wire [7:0] op;  // Operator ASCII code

// --- FSM (Control Unit) Instantiation ---
// The FSM receives status flags from the Datapath and issues control signals.
calc_fsm my_FSM (
    .clk(clk),
    .reset(reset),
    .enter(enter),
    .is_num(is_num),
    .is_operator(is_operator),
    .overflow(overflow),
    .ena_n1(ena_n1),
    .ena_n2(ena_n2),
    .ena_op(ena_op),
    .num_2(num_2),
    .another1(another1),
    .another2(another2),
    .finish(finish),
    .on_error(on_error)
); 

// --- Datapath (Execution Unit) Instantiation ---
// The Datapath handles data storage, ASCII conversion, and arithmetic operations via the ALU.
data_path my_DP(
    .data(data),
    .ena_n1(ena_n1),
    .ena_n2(ena_n2),
    .ena_op(ena_op),
    .num_2(num_2),
    .another1(another1),
    .another2(another2), 
    .finish(finish),
    .on_error(on_error),
    .clk(clk),
    .overflow(overflow),
    .is_num(is_num),
    .is_operator(is_operator),
    .enter(enter),
    .A(A), 
    .B(B),
    .op(op),
    .negative_flag(negative_flag)
); 

// --- Output Assignment ---
// Outputting the value of accumulator A as the final calculation result
assign result = A;
assign error_flag = on_error;

endmodule