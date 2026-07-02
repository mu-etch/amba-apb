module APB_TB();

    logic PCLK;
    logic PRESETn;

   always #1 PCLK = ~PCLK;  



    logic [31:0] PADDR;
    logic        PSEL;
    logic        PENABLE;
    logic        PWRITE;
    logic [31:0] PWDATA;
    logic [3:0]  PSTRB;
    logic [2:0]  PPROT;

    wire [31:0] PRDATA;
    wire        PREADY;



    AMBA_APB #(.Wait(0)) dut (
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .PADDR(PADDR),
        .PSELx(PSEL),
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PWDATA(PWDATA),
        .PSTRB(PSTRB),
        .PRDATA(PRDATA),
        .PREADY(PREADY)
    );


    task apb_write(input [31:0] addr, input [31:0] data);
    begin
       
        @(negedge PCLK);
        PADDR   <= addr;
        PWDATA  <= data;
        PSTRB   <= 4'h2;   
        PWRITE  <= 1;
        PSEL    <= 1;
        PENABLE <= 0;
        @(negedge PCLK);
        PENABLE <= 1;
        @(negedge PCLK);
        @(negedge PCLK);
        @(negedge PCLK);
        PSEL    <= 0;
        PENABLE <= 0;
        PWRITE  <= 0;
        PSTRB   <= 0;
    end
    endtask
    task apb_write_b2b(input [31:0] addr, input [31:0] data);
    begin
       
        @(negedge PCLK);
        PADDR   <= addr;
        PWDATA  <= data;
        PSTRB   <= 4'h1;   
        PWRITE  <= 1;
        PSEL    <= 1;
        @(negedge PCLK);
        PENABLE <= 1;
        @(negedge PCLK);
        @(negedge PCLK);
        @(negedge PCLK);
        PSEL    <= 1;
        PENABLE <= 0;
        PWRITE  <= 0;
        PSTRB   <= 0;
    end
    endtask

    task apb_read(input [31:0] addr, output [31:0] data);
    begin
        @(negedge PCLK);
        PADDR   <= addr;
        PWRITE  <= 0;
        PSEL    <= 1;
        PENABLE <= 0;
        PSTRB   <= 0;

        @(negedge PCLK);
        PENABLE <= 1;
        @(negedge PCLK);
        
        data = PRDATA;

        PSEL    <= 0;
        PENABLE <= 0;
    end
    endtask


    reg [31:0] rdata;
    initial begin
        // init
        PCLK    = 0;
        PRESETn= 0;
        PADDR  = 0;
        PSEL   = 0;
        PENABLE= 0;
        PWRITE = 0;
        PWDATA = 0;
        PSTRB  = 0;
        PPROT  = 0;

        repeat(3) @(negedge PCLK);
        PRESETn = 1;

    



    

        apb_write(32'h0, 32'h12345678);
        apb_write_b2b(32'h4, 32'h12347778);
        apb_write(32'h4, 32'h22222222);   // reg1
        apb_write(32'h8, 32'h33333333);   // reg2
        apb_write(32'hC, 32'h44444444);   // reg3

        apb_read(32'h0, rdata);
        $display("READ reg0 = %h", rdata);
        apb_read(32'h4, rdata);
        $display("reg1 = %h", rdata);
        apb_read(32'h8, rdata);
        $display("reg2 = %h", rdata);
        apb_read(32'hC, rdata);
        $display("reg3 = %h", rdata);




        #50;
        $finish;
    end

endmodule
