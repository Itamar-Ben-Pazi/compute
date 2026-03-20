

module alu
(input wire [15:0] A,  
input wire [15:0] B,
input wire  [7:0] op,
output reg [15:0] alu_result,
output reg overflow,
output reg is_negative
); 

reg [16:0] temp_add; 
reg [31:0] temp_mult;

always @(*) begin
    alu_result = 16'd0;
    overflow = 1'b0;
    is_negative = 1'b0;

    case (op)
    default: alu_result=0;
    8'h2B:begin
        temp_add = A + B;
        alu_result = temp_add[15:0]; // לוקחים רק את ה-16 ביטים החוקיים לתוצאה
        if (temp_add[16] == 1'b1) // בודקים את הביט ה-17
        overflow = 1'b1; end

    8'h2D: begin
        alu_result = A - B;
        if (B > A) begin
        alu_result = 16'd0;  
        is_negative = 1'b1; end end

    8'h2A: begin 
        temp_mult = A * B;
        alu_result = temp_mult[15:0];
        if (temp_mult[31:16] != 16'd0) // אם החצי העליון הוא לא אפס מוחלט
        overflow = 1'b1; end

 endcase
end

endmodule
