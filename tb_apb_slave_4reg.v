`timescale 1ns/1ps

module tb_apb_slave_4reg;
    parameter ADDR_WIDTH = 8;
    parameter DATA_WIDTH = 32;

    reg                   PCLK;
    reg                   PRESETn;
    reg  [ADDR_WIDTH-1:0] PADDR;
    reg                   PSEL;
    reg                   PENABLE;
    reg                   PWRITE;
    reg  [DATA_WIDTH-1:0] PWDATA;
    wire [DATA_WIDTH-1:0] PRDATA;
    wire                  PREADY;
    wire                  PSLVERR;

    apb_slave_4reg #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) dut (
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .PADDR(PADDR),
        .PSEL(PSEL),
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PWDATA(PWDATA),
        .PRDATA(PRDATA),
        .PREADY(PREADY),
        .PSLVERR(PSLVERR)
    );

    // 100 MHz clock (10ns period)
    initial begin
        PCLK = 1'b0;
        forever #5 PCLK = ~PCLK;
    end

    task apb_write(input [ADDR_WIDTH-1:0] addr, input [DATA_WIDTH-1:0] data);
        begin
            @(posedge PCLK);
            PADDR   <= addr;
            PWDATA  <= data;
            PWRITE  <= 1'b1;
            PSEL    <= 1'b1;
            PENABLE <= 1'b0; // SETUP phase

            @(posedge PCLK);
            PENABLE <= 1'b1; // ACCESS phase

            @(posedge PCLK);
            while (!PREADY) @(posedge PCLK);

            PSEL    <= 1'b0;
            PENABLE <= 1'b0;
            PWRITE  <= 1'b0;
        end
    endtask

    task apb_read(input [ADDR_WIDTH-1:0] addr);
        begin
            @(posedge PCLK);
            PADDR   <= addr;
            PWRITE  <= 1'b0;
            PSEL    <= 1'b1;
            PENABLE <= 1'b0; // SETUP phase

            @(posedge PCLK);
            PENABLE <= 1'b1; // ACCESS phase

            @(posedge PCLK);
            while (!PREADY) @(posedge PCLK);

            $display("[%0t ns] READ Addr=0x%02h -> PRDATA=0x%08h", $time, addr, PRDATA);

            PSEL    <= 1'b0;
            PENABLE <= 1'b0;
        end
    endtask

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_apb_slave_4reg);

        PRESETn = 1'b0;
        PADDR   = 8'h00;
        PSEL    = 1'b0;
        PENABLE = 1'b0;
        PWRITE  = 1'b0;
        PWDATA  = 32'h0;

        #22;
        PRESETn = 1'b1;

        apb_write(8'h00, 32'hA5A5_1111);
        apb_write(8'h04, 32'h5A5A_2222);
        apb_read(8'h00);
        apb_read(8'h04);

        #30;
        $finish;
    end
endmodule