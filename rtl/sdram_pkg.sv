package sdram_pkg;

    //----------------------------------------------------------
    // SDRAM Commands
    //----------------------------------------------------------

    typedef enum logic [3:0]
    {
        CMD_NOP        = 4'b0111,
        CMD_ACTIVE     = 4'b0011,
        CMD_READ       = 4'b0101,
        CMD_WRITE      = 4'b0100,
        CMD_PRECHARGE  = 4'b0010,
        CMD_REFRESH    = 4'b0001,
        CMD_LOAD_MODE  = 4'b0000
    } sdram_cmd_t;

    //----------------------------------------------------------
    // Initialization FSM States
    //----------------------------------------------------------

    typedef enum logic [3:0]
{
    INIT_WAIT_POWERUP,

    INIT_PRECHARGE_CMD,
    INIT_WAIT_TRP,

    INIT_REFRESH1_CMD,
    INIT_WAIT_TRFC1,

    INIT_REFRESH2_CMD,
    INIT_WAIT_TRFC2,

    INIT_LOAD_MODE_CMD,
    INIT_WAIT_TMRD,

    INIT_DONE

} init_state_t;

 //--------------------------------------------------
// Command FSM States
//--------------------------------------------------

typedef enum logic [3:0]
{
    ST_IDLE,
    ST_ACTIVATE,
    ST_WAIT_TRCD,
    ST_READ,
    ST_WRITE,
    ST_WAIT_CL,
    ST_CAPTURE,
    ST_WAIT_TWR,
    ST_PRECHARGE,
    ST_WAIT_TRP,
    ST_REFRESH,
    ST_WAIT_TRFC,
    ST_DONE

} cmd_state_t;

typedef enum logic [2:0]
{
    REF_IDLE,
    REF_COUNT,
    REF_REQUEST,
    REF_COMMAND,
    REF_WAIT_TRFC

} refresh_state_t;


//----------------------------------------------------------
    // Timing Parameters
    //----------------------------------------------------------

    localparam int unsigned POWERUP_DELAY = 10000;
    localparam int unsigned tRCD = 3;
    localparam int unsigned tRP  = 3;
    localparam int unsigned tRFC = 8;
    localparam int unsigned BURST_LENGTH = 4;
    localparam logic [12:0] MODE_REGISTER = 13'b0000000110011;
    localparam int unsigned tMRD = 2;
    localparam int unsigned tRC = 9;
    localparam int unsigned REFRESH_PERIOD = 780;
    localparam int unsigned tRAS = 6;
    localparam int unsigned tWR  = 2;
    localparam int unsigned CAS_LATENCY = 3;

endpackage