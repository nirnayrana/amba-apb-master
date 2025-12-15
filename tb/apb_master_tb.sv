module apb_master_tb;
    logic clk, rst_n;
    logic [31:0] cpu_addr, cpu_wdata;
    logic cpu_mem_write, cpu_mem_read;
    logic [31:0] cpu_rdata;
    logic cpu_stall;
    logic [31:0] paddr, pwdata;
    logic pwrite, psel, penable;
    logic [31:0] prdata;
    logic pready;
    apb_master dut (
        .clk(clk), .rst_n(rst_n),
        .cpu_addr(cpu_addr), .cpu_wdata(cpu_wdata),
        .cpu_mem_write(cpu_mem_write), .cpu_mem_read(cpu_mem_read),
        .cpu_rdata(cpu_rdata), .cpu_stall(cpu_stall),
        .paddr(paddr), .pwdata(pwdata),
        .pwrite(pwrite), .psel(psel), .penable(penable),
        .prdata(prdata), .pready(pready)
    );
    always #5 clk = ~clk;
    initial begin
        $dumpfile("apb_master.vcd");
        $dumpvars(0, apb_master_tb);
        clk = 0; rst_n = 0;
        cpu_addr = 0; cpu_wdata = 0;
        cpu_mem_write = 0; cpu_mem_read = 0;
        pready = 0; prdata = 0;
        #10 rst_n = 1;
        #10; 
        $display("--- TEST 1: CPU Write Request ---");
        @(negedge clk);
        cpu_addr = 32'hAA;
        cpu_wdata = 32'h55;
        cpu_mem_write = 1;
        @(posedge clk); 
        #1; 
        if (cpu_stall) $display("SUCCESS: CPU is Stalled correctly.");
        else           $error("ERROR: CPU was not Stalled!");
        wait(cpu_stall == 0); 
        @(negedge clk);
        cpu_mem_write = 0;
        $display("SUCCESS: Write Transaction Completed.");
        #20;
        $display("--- TEST 2: CPU Read Request ---");
        @(negedge clk);
        cpu_addr = 32'hBB;
        cpu_mem_read = 1;
        wait(cpu_stall == 0); 
        if (cpu_rdata == 32'h9999) $display("SUCCESS: CPU Received Data 0x9999");
        else $error("ERROR: CPU Received Wrong Data: %h", cpu_rdata);
        @(negedge clk);
        cpu_mem_read = 0;
        #50;
        $finish;
    end
    always @(posedge clk) begin
        if (psel && penable) begin
            repeat(2) @(posedge clk); 
            pready <= 1;   
            prdata <= 32'h9999; 
            @(posedge clk);     
            pready <= 0;       
        end
    end
endmodule