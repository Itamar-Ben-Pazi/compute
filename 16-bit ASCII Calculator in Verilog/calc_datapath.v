module data_path(
    input [7:0]data,
    input wire ena_n1,
    input wire ena_n2,
    input wire ena_op,
    input wire num_2,
    input wire another1,
    input wire another2,
    input wire finish,
    input wire on_error,
    input wire clk,
    output wire overflow,
    output wire is_num,
    output wire is_operator,
    output wire enter,
    output reg[15:0] A, 
    output reg [15:0] B,
    output reg [7:0] op,
    output reg negative_flag
);

assign is_num = (data >= 8'h30) && (data <= 8'h39); // בודק אם זה בין '0' ל-'9' ב-ASCII
assign is_operator = (data == 8'h2B) || // בדיקה אם זה פלוס '+'
                     (data == 8'h2D) || // בדיקה אם זה מינוס '-'
                     (data == 8'h2A);   // בדיקה אם זה כפל '*'
assign enter = (data == 8'h0D) || (data == 8'h3D); // בדיקה אם זה אנטר או שווה '='

// --- ALU connect ---
wire [15:0] alu_result;
wire alu_neg;

alu my_alu (
    .A(A),
    .B(B),
    .op(op),
    .alu_result(alu_result),
    .overflow(overflow),
    .is_negative(alu_neg)
);


always @(posedge clk) begin

    // A managment
    if(ena_n1) begin
        A <= data - 8'h30;
        negative_flag <= 1'b0; end 
    else if(another1) 
        A <= (A * 10) + (data - 8'h30); 
    else if(on_error) begin 
        A<=0;
        negative_flag <= 1'b0; end
    else if(finish||num_2) begin
        A <= alu_result; 
        negative_flag <= alu_neg; end

    // B managment
    if(ena_n2) 
        B <= data - 8'h30;
    else if(another2) 
        B <= (B * 10) + (data - 8'h30);    

    // op managment
  if(ena_op || num_2) 
        op <= data;

end


endmodule