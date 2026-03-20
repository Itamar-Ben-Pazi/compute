module calc_fsm (
    input wire clk,
    input wire reset,
    input wire enter,
    input wire is_num,
    input wire is_operator,
    input wire overflow,
    output wire ena_n1,
    output wire ena_n2,
    output wire ena_op,
    output wire num_2,
    output wire another1,
    output wire another2,
    output wire finish,
    output wire on_error
);

parameter WAIT_NUM1 = 3'd0 ;
parameter WAIT_OP = 3'd1;
parameter WAIT_NUM2 = 3'd2;
parameter WAIT_ENTER = 3'd3;
parameter DONE = 3'd4;
parameter ERROR = 3'd5;

reg [2:0] state, next_state;

always @(*) begin
    next_state=state;
    case(state)
    WAIT_NUM1: next_state= (is_num)? WAIT_OP:WAIT_NUM1;
    WAIT_OP : next_state= (is_operator)? WAIT_NUM2: WAIT_OP;
    WAIT_NUM2: next_state= (is_num)? WAIT_ENTER: WAIT_NUM2;
    WAIT_ENTER: begin
        if(enter) begin
            if(~overflow) next_state=DONE;
            else next_state=ERROR; end
        else if(is_operator) begin
            if(~overflow) next_state=WAIT_NUM2;
            else next_state=ERROR; end end
    DONE: next_state= WAIT_NUM1; 
    ERROR: next_state=(reset)? WAIT_NUM1:ERROR;

    endcase
end
    
always @(posedge clk) begin
    if(reset) state<=WAIT_NUM1;
    else state<=next_state; end

assign ena_n1 = (state==WAIT_NUM1)&&(is_num);
assign ena_n2 = (state==WAIT_NUM2)&&(is_num);
assign ena_op = (state==WAIT_OP)&&(is_operator);
assign num_2 = (state==WAIT_ENTER)&&(is_operator);
assign another1 = (state==WAIT_OP)&&(is_num);
assign another2 = (state==WAIT_ENTER)&&(is_num);
assign finish = (state==WAIT_ENTER)&&(enter);
assign on_error = (state==ERROR);


endmodule