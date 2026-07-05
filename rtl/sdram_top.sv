module sdram_top
#(
    parameter int unsigned ADDR_WIDTH = 13,
    parameter int unsigned DATA_WIDTH = 16
)
(
    input logic clk,
    input logic rst,

    //-------------------------
    // User Interface
    //-------------------------

    input logic req_valid,
    input logic req_write,

    input logic [ADDR_WIDTH-1:0] row_addr,
    input logic [ADDR_WIDTH-1:0] col_addr,

    input logic [1:0] bank_addr,

    input logic [DATA_WIDTH-1:0] wr_data,

    output logic [DATA_WIDTH-1:0] rd_data,
    output logic rd_valid,

    output logic busy,
    output logic done,

    //-------------------------
    // SDRAM
    //-------------------------

    output logic cke,

    output logic cs_n,
    output logic ras_n,
    output logic cas_n,
    output logic we_n,

    output logic [ADDR_WIDTH-1:0] addr,

    output logic [1:0] ba,

    inout wire [DATA_WIDTH-1:0] dq
);

//------------------------------------------------------------
// Initialization Signals
//------------------------------------------------------------

logic init_done;

logic init_cs_n;
logic init_ras_n;
logic init_cas_n;
logic init_we_n;

logic [ADDR_WIDTH-1:0] init_addr;
logic [1:0]            init_ba;

//------------------------------------------------------------
// Command FSM Signals
//------------------------------------------------------------

logic cmd_cs_n;
logic cmd_ras_n;
logic cmd_cas_n;
logic cmd_we_n;

logic [ADDR_WIDTH-1:0] cmd_addr;
logic [1:0]            cmd_ba;

logic [DATA_WIDTH-1:0] cmd_rd_data;
logic cmd_rd_valid;

logic cmd_busy;
logic cmd_done;

//------------------------------------------------------------
// Refresh Controller
//------------------------------------------------------------

logic refresh_req;
logic refresh_active;

//------------------------------------------------------------
// DQ Signals
//------------------------------------------------------------

logic [DATA_WIDTH-1:0] dq_in;
logic [DATA_WIDTH-1:0] dq_out;

logic dq_oe;

assign dq = dq_oe ? dq_out : 'bz;

assign dq_in = dq;

init_fsm u_init
(
    .clk(clk),
    .rst(rst),

    .cke(cke),

    .cs_n(init_cs_n),
    .ras_n(init_ras_n),
    .cas_n(init_cas_n),
    .we_n(init_we_n),

    .addr(init_addr),
    .ba(init_ba),

    .init_done(init_done)
);

command_fsm
#(
    .ADDR_WIDTH(ADDR_WIDTH),
    .DATA_WIDTH(DATA_WIDTH)
)
u_cmd
(
    .clk(clk),
    .rst(rst),

    .init_done(init_done),

    .refresh_req(refresh_req),

    .req_valid(req_valid),
    .req_write(req_write),
    .rd_valid(cmd_rd_valid),

    .dq_in(dq_in),

    .row_addr(row_addr),
    .col_addr(col_addr),
    .bank_addr(bank_addr),

    .wr_data(wr_data),

    .cs_n(cmd_cs_n),
    .ras_n(cmd_ras_n),
    .cas_n(cmd_cas_n),
    .we_n(cmd_we_n),

    .addr(cmd_addr),
    .ba(cmd_ba),

    .dq_out(dq_out),
    .dq_oe(dq_oe),

    .rd_data(cmd_rd_data),

    .busy(cmd_busy),
    .done(cmd_done)
);

refresh_controller
u_refresh
(
    .clk(clk),
    .rst(rst),

    .controller_busy(cmd_busy),

    .refresh_req(refresh_req),

    .refresh_active(refresh_active)
);

always_comb begin

    // Defaults
    cs_n = cmd_cs_n;
    ras_n = cmd_ras_n;
    cas_n = cmd_cas_n;
    we_n  = cmd_we_n;

    addr  = cmd_addr;
    ba    = cmd_ba;

    if (!init_done) begin

        cs_n = init_cs_n;
        ras_n = init_ras_n;
        cas_n = init_cas_n;
        we_n  = init_we_n;

        addr = init_addr;
        ba   = init_ba;

    end

end

assign rd_data = cmd_rd_data;

assign busy = !init_done || cmd_busy;

assign rd_valid = cmd_rd_valid;

assign done = cmd_done;

endmodule