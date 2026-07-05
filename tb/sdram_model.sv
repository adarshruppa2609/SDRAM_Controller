`timescale 1ns/1ps

import sdram_pkg::*;

module sdram_model
#(
    parameter int unsigned ADDR_WIDTH = 13,
    parameter int unsigned DATA_WIDTH = 16,
    parameter int unsigned ROWS = 8192,
    parameter int unsigned COLS = 1024
)
(
    input logic clk,
    input logic rst,

    input logic cke,

    input logic cs_n,
    input logic ras_n,
    input logic cas_n,
    input logic we_n,

    input logic [ADDR_WIDTH-1:0] addr,
    input logic [1:0]            ba,

    inout wire [DATA_WIDTH-1:0] dq
);
//------------------------------------------------------
// SDRAM Memory Array
//------------------------------------------------------

logic [DATA_WIDTH-1:0] memory [0:ROWS-1][0:COLS-1];
//------------------------------------------------------
// Internal Registers
//------------------------------------------------------

logic row_open;

logic [ADDR_WIDTH-1:0] active_row;
logic [1:0]            active_bank;
logic [2:0] cl_counter;
logic       read_pending;
logic read_drive_done;

logic [12:0] read_row;
logic [12:0] read_col;

logic [DATA_WIDTH-1:0] dq_out;
logic                  dq_drive;
assign dq = dq_drive ? dq_out : 'bz;

initial
begin

    row_open   = 1'b0;
    dq_drive   = 1'b0;

    active_row  = '0;
    active_bank = '0;

end

always_ff @(posedge clk)
begin

if(rst)
    begin

        row_open <= 0;

        active_row  <= 0;
        active_bank <= 0;

        dq_drive <= 0;
        dq_out   <= 0;

        read_pending <= 0;
        cl_counter   <= 0;

    end

    if(cke)
    begin

        unique case({cs_n,ras_n,cas_n,we_n})

            CMD_ACTIVE:
            begin

                active_row  <= addr;
                active_bank <= ba;

                row_open <= 1'b1;

                $display("[%0t] ACTIVE Row=%0d Bank=%0d",
                         $time, addr, ba);

            end
            CMD_WRITE:
            begin

                if(row_open)
                begin

                    memory[active_row][addr] <= dq;

                    $display("[%0t] WRITE Row=%0d Col=%0d Data=%h",
                              $time,
                              active_row,
                              addr,
                              dq);

                end

            end
            CMD_READ:
begin

    if(row_open)
    begin

        read_pending <= 1'b1;
        read_drive_done <= 1'b0;

        cl_counter <= 0;

        read_row <= active_row;
        read_col <= addr;

    end

end
            CMD_PRECHARGE:
            begin

                row_open <= 1'b0;

                $display("[%0t] PRECHARGE",$time);

            end
            CMD_REFRESH:
            begin

                $display("[%0t] AUTO REFRESH",$time);

            end
            default:
            begin

                dq_drive <= 1'b0;

            end

        endcase
        
        //------------------------------------------------
// CAS Latency Pipeline
//------------------------------------------------

if(read_pending)
begin

    if(cl_counter == CAS_LATENCY)
    begin

        dq_out <= memory[read_row][read_col];

        dq_drive <= 1'b1;
        read_pending <= 1'b0;
        read_drive_done <= 1'b1;

        $display("[%0t] READ Row=%0d Col=%0d Data=%h",
                 $time,
                 read_row,
                 read_col,
                 memory[read_row][read_col]);

    end
    else
    begin

        cl_counter <= cl_counter + 1;

    end

end
if(read_drive_done)
begin
    dq_drive <= 1'b0;
    read_drive_done <= 1'b0;
end

    end

end

endmodule