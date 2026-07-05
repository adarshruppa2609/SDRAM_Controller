`timescale 1ns/1ps

import sdram_pkg::*;

module init_fsm
(
    input  logic clk,
    input  logic rst,

    output logic cke,

    output logic cs_n,
    output logic ras_n,
    output logic cas_n,
    output logic we_n,

    output logic [12:0] addr,
    output logic [1:0]  ba,

    output logic init_done
);

init_state_t current_state,next_state;

parameter int COUNTER_WIDTH = 16;

logic [COUNTER_WIDTH-1:0] counter;
parameter logic [12:0] MODE_REGISTER =
    13'b0000000110011;


//////////////////////////////////////////////////////////////
// State Register
//////////////////////////////////////////////////////////////

always_ff @(posedge clk)
begin

    if(rst)
        current_state <= INIT_WAIT_POWERUP;
    else
        current_state <= next_state;

end

//////////////////////////////////////////////////////////////
// Counter
//////////////////////////////////////////////////////////////

always_ff @(posedge clk)
begin

    if(rst)
        counter <= 0;

    else if(current_state!=next_state)
        counter <= '0;

    else
        counter <= counter + 1'b1;

end

//////////////////////////////////////////////////////////////
// Next State Logic
//////////////////////////////////////////////////////////////

always_comb
begin

next_state = current_state;

unique case(current_state)

INIT_WAIT_POWERUP:
begin
    if(counter==POWERUP_DELAY)
        next_state=INIT_PRECHARGE_CMD;
end

INIT_PRECHARGE_CMD:
    next_state = INIT_WAIT_TRP;

INIT_WAIT_TRP:
begin
    if(counter==tRP)
        next_state=INIT_REFRESH1_CMD;
end

INIT_REFRESH1_CMD:
    next_state = INIT_WAIT_TRFC1;

INIT_WAIT_TRFC1:
begin
    if(counter==tRFC)
        next_state=INIT_REFRESH2_CMD;
end

INIT_REFRESH2_CMD:
    next_state = INIT_WAIT_TRFC2;

INIT_WAIT_TRFC2:
begin
    if(counter==tRFC)
        next_state=INIT_LOAD_MODE_CMD;
end

INIT_LOAD_MODE_CMD:
    next_state = INIT_WAIT_TMRD;

INIT_WAIT_TMRD:
begin
    if(counter==tMRD)
        next_state=INIT_DONE;
end

INIT_DONE:
    next_state=INIT_DONE;

default:
    next_state=INIT_WAIT_POWERUP;

endcase

end

//////////////////////////////////////////////////////////////
// Output Logic
//////////////////////////////////////////////////////////////

always_comb
begin

//----------------------------------------------
// Default Outputs
//----------------------------------------------

cke      = 1'b1;

cs_n     = 1'b0;
ras_n    = 1'b1;
cas_n    = 1'b1;
we_n     = 1'b1;

addr      = 13'd0;
ba        = 2'd0;

init_done = 1'b0;

//----------------------------------------------

unique case(current_state)

INIT_PRECHARGE_CMD:
begin

    {cs_n,ras_n,cas_n,we_n}=CMD_PRECHARGE;

    addr[10]=1'b1;      // Precharge All Banks

end

INIT_REFRESH1_CMD:
begin

    {cs_n,ras_n,cas_n,we_n}=CMD_REFRESH;

end

INIT_REFRESH2_CMD:
begin

    {cs_n,ras_n,cas_n,we_n}=CMD_REFRESH;

end

INIT_LOAD_MODE_CMD:
begin

    {cs_n,ras_n,cas_n,we_n}=CMD_LOAD_MODE;

    addr = MODE_REGISTER;

end

INIT_DONE:
begin

    init_done=1'b1;

    {cs_n,ras_n,cas_n,we_n}=CMD_NOP;

end

default:
begin

    {cs_n,ras_n,cas_n,we_n}=CMD_NOP;

end

endcase

end

endmodule