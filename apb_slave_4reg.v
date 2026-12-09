module apb_slave_4reg #(
    parameter ADDR_WIDTH = 8,
    parameter DATA_WIDTH = 32
)(
    input  wire                   PCLK,
    input  wire                   PRESETn,      // Active-low reset
    input  wire [ADDR_WIDTH-1:0]  PADDR,
    input  wire                   PSEL,
    input  wire                   PENABLE,
    input  wire                   PWRITE,
    input  wire [DATA_WIDTH-1:0]  PWDATA,
    output reg  [DATA_WIDTH-1:0]  PRDATA,
    output wire                   PREADY,
    output wire                   PSLVERR
);

    // 4 Memory-mapped registers (offsets: 0x00, 0x04, 0x08, 0x0C)
    reg [DATA_WIDTH-1:0] reg0;
    reg [DATA_WIDTH-1:0] reg1;
    reg [DATA_WIDTH-1:0] reg2;
    reg [DATA_WIDTH-1:0] reg3;

    // Simple 1-wait-state example on write/read (set to 0 for 0-wait-state)
    reg wait_cnt;
    wire transfer_active = PSEL && PENABLE;

    always @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            wait_cnt <= 1'b0;
        end else if (PSEL && !PENABLE) begin
            wait_cnt <= 1'b1; // 1 wait cycle in ACCESS phase
        end else if (transfer_active && (wait_cnt > 1'b0)) begin
            wait_cnt <= wait_cnt - 1'b1;
        end else begin
            wait_cnt <= 1'b0;
        end
    end

    assign PREADY  = transfer_active ? (wait_cnt == 1'b0) : 1'b1;
    assign PSLVERR = 1'b0; // Can add address/range error logic if needed

    // Write & Read logic during ACCESS phase when PREADY is asserted
    always @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            reg0   <= {DATA_WIDTH{1'b0}};
            reg1   <= {DATA_WIDTH{1'b0}};
            reg2   <= {DATA_WIDTH{1'b0}};
            reg3   <= {DATA_WIDTH{1'b0}};
            PRDATA <= {DATA_WIDTH{1'b0}};
        end else if (transfer_active && PREADY) begin
            if (PWRITE) begin
                case (PADDR[3:2])
                    2'b00: reg0 <= PWDATA;
                    2'b01: reg1 <= PWDATA;
                    2'b10: reg2 <= PWDATA;
                    2'b11: reg3 <= PWDATA;
                endcase
            end else begin
                case (PADDR[3:2])
                    2'b00: PRDATA <= reg0;
                    2'b01: PRDATA <= reg1;
                    2'b10: PRDATA <= reg2;
                    2'b11: PRDATA <= reg3;
                endcase
            end
        end
    end

endmodule
