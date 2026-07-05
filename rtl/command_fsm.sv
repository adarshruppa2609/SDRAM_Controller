`timescale 1ns/1ps
import sdram_pkg::*;

module command_fsm
#(
    parameter int unsigned ADDR_WIDTH = 13,
    parameter int unsigned DATA_WIDTH = 16
)
(
    input logic clk,
    input logic rst,

    input logic init_done,
    input logic refresh_req,

    input logic req_valid,
    input logic req_write,
    input  logic [DATA_WIDTH-1:0] dq_in,
    input logic [ADDR_WIDTH-1:0] row_addr,
    input logic [ADDR_WIDTH-1:0] col_addr,
    input logic [1:0] bank_addr,
    input logic [DATA_WIDTH-1:0] wr_data,

    output logic cs_n,
    output logic ras_n,
    output logic cas_n,
    output logic we_n,

    output logic [DATA_WIDTH-1:0] rd_data,
    output logic rd_valid,
    output logic [ADDR_WIDTH-1:0] addr,
    output logic [1:0] ba,
    output logic [DATA_WIDTH-1:0] dq_out,
    output logic                  dq_oe,

    output logic busy,
    output logic done
);

logic                req_is_read;
logic                req_is_write;

logic [12:0]         row_reg;
logic [12:0]         col_reg;
logic [1:0]          bank_reg;
logic [DATA_WIDTH-1:0] wr_data_reg;
logic [DATA_WIDTH-1:0] rd_data_reg;

cmd_state_t current_state,next_state;

localparam int unsigned TIMER_WIDTH = 8;

logic [TIMER_WIDTH-1:0] timer;

always_ff @(posedge clk)
begin

    if(rst)
        current_state <= ST_IDLE;
    else
        current_state <= next_state;

end

always_ff @(posedge clk)
begin

    if(rst)
        timer <= '0;

    else if(current_state != next_state)
        timer <= '0;

    else
        timer <= timer + 1'b1;

end

always_comb
begin

next_state = current_state;

unique case(current_state)

ST_IDLE:
begin
    if(!init_done)
       next_state = ST_IDLE;

    else if(refresh_req)
       next_state = ST_REFRESH;

    else if(init_done&&(req_valid))
            next_state = ST_ACTIVATE;

end

ST_ACTIVATE:

    next_state = ST_WAIT_TRCD;

ST_WAIT_TRCD:
begin

    if(timer == tRCD)
    begin

        if(req_is_write)
            next_state = ST_WRITE;

        else
            next_state = ST_READ;

    end

end

ST_READ:

    next_state = ST_WAIT_CL;

ST_WAIT_CL:
begin

    if(timer == CAS_LATENCY)
        next_state = ST_CAPTURE;

end

ST_CAPTURE:

    next_state = ST_PRECHARGE;

ST_WRITE:

    next_state = ST_WAIT_TWR;

ST_WAIT_TWR:
begin

    if(timer >= tWR)
        next_state = ST_PRECHARGE;

end

ST_PRECHARGE:

    next_state = ST_WAIT_TRP;

ST_WAIT_TRP:
begin

    if(timer == tRP)
        next_state = ST_REFRESH;

end

ST_REFRESH:
begin
    next_state = ST_WAIT_TRFC;
end

ST_WAIT_TRFC:
begin
    if (timer == tRFC)
        next_state = ST_DONE;
end

ST_DONE:

    next_state = ST_IDLE;

default:

    next_state = ST_IDLE;

endcase

end


always_ff @(posedge clk)
begin

    if(rst)
    begin
        req_is_read  <= 0;
        req_is_write <= 0;

        row_reg  <= '0;
        col_reg  <= '0;
        bank_reg <= '0;
        
        wr_data_reg  <= '0;
        rd_data_reg <= '0;
    end

    else if(current_state==ST_IDLE && (req_valid))
    begin

        req_is_write <= req_valid && req_write;
        req_is_read  <= req_valid && !req_write;

        row_reg  <= row_addr;
        col_reg  <= col_addr;
        bank_reg <= bank_addr;
        
        wr_data_reg  <= wr_data;

    end
    
    else if(current_state == ST_CAPTURE)
    begin
    $display("[%0t] CAPTURE state=%0d timer=%0d dq_in=%h",
             $time, current_state, timer, dq_in);

        rd_data_reg <= dq_in;
        rd_valid    <= 1'b1;
    end

end

always_comb
begin

    //---------------------------------
    // Defaults
    //---------------------------------

    {cs_n,ras_n,cas_n,we_n}=CMD_NOP;

    addr = '0;
    ba   = '0;

    busy = 1'b1;
    done = 1'b0;

if(current_state==ST_IDLE)
begin
    busy=1'b0;
end

if(current_state==ST_ACTIVATE)
begin

    {cs_n,ras_n,cas_n,we_n}=CMD_ACTIVE;

    addr = row_reg;

    ba = bank_reg;

end

if(current_state==ST_WAIT_TRCD)
begin

    {cs_n,ras_n,cas_n,we_n}=CMD_NOP;

end

if(current_state==ST_READ)
begin

    {cs_n,ras_n,cas_n,we_n}=CMD_READ;

    addr <= col_reg;

    ba = bank_reg;

    dq_oe = 1'b0;

end

if(current_state==ST_WRITE)
begin

    {cs_n,ras_n,cas_n,we_n}=CMD_WRITE;

    addr <= col_reg;

    ba = bank_reg;

    dq_out=wr_data_reg;
    dq_oe=1'b1;

end

if(current_state==ST_WAIT_CL)
begin
    {cs_n,ras_n,cas_n,we_n}=CMD_NOP;
end

if(current_state==ST_CAPTURE)
begin
    {cs_n,ras_n,cas_n,we_n}=CMD_NOP;
end

if(current_state==ST_WAIT_TWR)
begin
    {cs_n,ras_n,cas_n,we_n}=CMD_NOP;
end

if(current_state==ST_PRECHARGE)
begin

    {cs_n,ras_n,cas_n,we_n}=CMD_PRECHARGE;

    addr[10]=1'b1;

end

if(current_state==ST_WAIT_TRP)
begin

    {cs_n,ras_n,cas_n,we_n}=CMD_NOP;

end

if(current_state==ST_REFRESH)
begin

    {cs_n,ras_n,cas_n,we_n}=CMD_REFRESH;

end

if(current_state==ST_WAIT_TRFC)
begin

    {cs_n,ras_n,cas_n,we_n}=CMD_NOP;

end

if(current_state==ST_DONE)
begin

    busy=0;

    done=1'b1;

    {cs_n,ras_n,cas_n,we_n}=CMD_NOP;

end

end

assign rd_data = rd_data_reg;

endmodule