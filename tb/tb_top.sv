`timescale 1ns/1ps

module tb_top;

parameter ADDR_WIDTH = 13;
parameter DATA_WIDTH = 16;

logic clk;
logic rst;

//--------------------------------------------------
// User Interface
//--------------------------------------------------

logic req_valid;
logic req_write;

logic [ADDR_WIDTH-1:0] row_addr;
logic [ADDR_WIDTH-1:0] col_addr;
logic [1:0]            bank_addr;

logic [DATA_WIDTH-1:0] wr_data;
logic [DATA_WIDTH-1:0] rd_data;

logic busy;
logic done;
logic rd_valid;

//--------------------------------------------------
// SDRAM Interface
//--------------------------------------------------

logic cke;

logic cs_n;
logic ras_n;
logic cas_n;
logic we_n;

logic [ADDR_WIDTH-1:0] addr;
logic [1:0]            ba;

wire [DATA_WIDTH-1:0] dq;

sdram_top #(
    .ADDR_WIDTH(ADDR_WIDTH),
    .DATA_WIDTH(DATA_WIDTH)
)
dut
(
    .clk(clk),
    .rst(rst),

    .req_valid(req_valid),
    .req_write(req_write),

    .row_addr(row_addr),
    .col_addr(col_addr),
    .bank_addr(bank_addr),

    .wr_data(wr_data),

    .rd_data(rd_data),
    .rd_valid(rd_valid),
    .busy(busy),
    .done(done),

    .cke(cke),

    .cs_n(cs_n),
    .ras_n(ras_n),
    .cas_n(cas_n),
    .we_n(we_n),

    .addr(addr),
    .ba(ba),

    .dq(dq)
);

sdram_model #(
    .ADDR_WIDTH(ADDR_WIDTH),
    .DATA_WIDTH(DATA_WIDTH)
)
mem
(
    .clk(clk),

    .cke(cke),

    .cs_n(cs_n),
    .ras_n(ras_n),
    .cas_n(cas_n),
    .we_n(we_n),

    .addr(addr),
    .ba(ba),

    .dq(dq)
);

initial
    clk = 0;

always #5 clk = ~clk;

initial
begin

    rst = 1;

    req_valid = 0;
    req_write = 0;

    row_addr = 0;
    col_addr = 0;
    bank_addr = 0;

    wr_data = 0;

    #100;

    rst = 0;

end

initial
begin

    wait(!busy);

    $display("--------------------------------");
    $display("Initialization Complete");
    $display("--------------------------------");

end

initial
begin

    wait(!busy);

    @(posedge clk);

    //---------------------------------------
    // Write
    //---------------------------------------
    @(negedge clk);
    row_addr  = 13'd5;
    col_addr  = 13'd20;
    bank_addr = 2'd0;

    wr_data = 16'hABCD;

    req_write = 1;
    req_valid = 1;

    @(posedge clk);
    @(negedge clk);

    req_valid = 0;
    req_write = 0;

    wait(done == 1'b1);
    @(posedge clk);
    wait(done == 1'b0);

    //---------------------------------------
    // Read
    //---------------------------------------

    @(negedge clk);

    row_addr = 13'd5;
    col_addr = 13'd20;

    req_write = 0;
    req_valid = 1;

    @(posedge clk);
    @(negedge clk);

    req_valid = 0;

    wait(done == 1'b1);
    @(posedge clk);
    wait(done == 1'b0);

   //---------------------------------------
   // Compare
   //---------------------------------------

   @(posedge clk);   // Give rd_data one clock to settle

   $display("--------------------------------");
   $display("Expected = abcd");
   $display("Received = %h", rd_data);
   $display("--------------------------------");

   if (rd_data === 16'hABCD)
        $display("******** PASS ********");
   else
        $display("******** FAIL ********");

   #100;
   $finish;

end

initial
begin

    $dumpfile("sdram.vcd");
    $dumpvars(0,tb_top);

end

endmodule