module refresh_controller
#(
    parameter int unsigned COUNTER_WIDTH = 16
)
(
    input  logic clk,
    input  logic rst,

    input  logic controller_busy,

    output logic refresh_req,

    output logic refresh_active
);

refresh_state_t current_state;
refresh_state_t next_state;

logic [COUNTER_WIDTH-1:0] refresh_counter;
logic [COUNTER_WIDTH-1:0] wait_counter;

always_ff @(posedge clk) begin
    if (rst)
        wait_counter <= '0;
    else if (current_state != REF_WAIT_TRFC)
        wait_counter <= '0;
    else if (wait_counter < tRFC)
        wait_counter <= wait_counter + 1'b1;
end

always_ff @(posedge clk) begin

    if (rst)
        current_state <= REF_COUNT;
    else
        current_state <= next_state;

end

always_ff @(posedge clk) begin

    if (rst)
        refresh_counter <= '0;

    else if (current_state != next_state)
        refresh_counter <= '0;

    else if (current_state == REF_COUNT)
        refresh_counter <= refresh_counter + 1'b1;

end

always_comb begin

    next_state = current_state;

    unique case (current_state)

        REF_COUNT: begin
            if (refresh_counter == REFRESH_PERIOD)
                next_state = REF_REQUEST;
        end

        REF_REQUEST: begin
            if (!controller_busy)
                next_state = REF_COMMAND;
        end

        REF_COMMAND: begin
            next_state = REF_WAIT_TRFC;
        end

        REF_WAIT_TRFC: begin
            if (wait_counter == tRFC)
                next_state = REF_COUNT;
        end

        default:
            next_state = REF_COUNT;

    endcase

end

always_comb begin

    refresh_req    = 1'b0;
    refresh_active = 1'b0;

    unique case (current_state)

        REF_REQUEST:
            refresh_req = 1'b1;

        REF_COMMAND,
        REF_WAIT_TRFC:
            refresh_active = 1'b1;

        default: begin
        end

    endcase

end

endmodule