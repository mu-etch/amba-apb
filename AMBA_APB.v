module AMBPA_APB (
input   wire            PCLK,
input   wire            PRESETn,
input   wire	[31:0] 	  PADDR,      
input   wire			      PSELx,
input   wire			      PENABLE,   
input   wire			      PWRITE,
input   wire	[31:0]	  PWDATA,   
input   wire	[3:0]	    PSTRB,   	
output  reg			        PREADY,
output	reg		[31:0]	  PRDATA
) ;

localparam [1:0] IDLE   = 2'b00,
                 SETUP  = 2'b01,
                 ACCESS = 2'b11 ;

reg current_state ; 
reg next_state    ;

reg [31:0] Reg0, Reg1, Reg2, Reg3 ;

reg [7:0] counter ;

always @ (posedge PCLK or negedge PRESETn)
  begin
    if (!PRESETn)
     begin
       current_state <= IDLE ;
     end
     else
       current_state <= next_state ;
  end

 always @ (*)
   begin
     case (current_state)
       IDLE : if (PSELx)
               next_state = SETUP ;
              else
               next_state = IDLE ;

       SETUP : if (PSELx && PENABLE)
                next_state = ACCESS ;
              else if (!PSELx)
                next_state = IDLE ; 
              else
                next_state = SETUP ;

       ACCESS : if (PREADY && PSELx)
                 next_state = SETUP ;
                else if (PREADY && !PSELx)
                 next_state = IDLE ;
                else 
                 next_state = ACCESS ;


       default : next_state = IDLE ;

     endcase
   end

  always @ (posedge PCLK or negedge PRESETn)
   begin
     if (!PRESETn)
      counter <= 'b0 ;
     else if (current_state != SETUP  && next_state == SETUP)
      counter <= 'd2 ;
     else if (current_state == ACCESS && counter != 'd0)
      counter <= counter - 'd1 ;
   end

  always @ (*)
   begin
     if (current_state == ACCESS && counter == 'd0)
       PREADY = 'b1 ;
     else
       PREADY = 'b0 ;
   end 

always @ (posedge PCLK or negedge PRESETn)
  begin
    if (!PRESETn)
     begin
       Reg0 <= 'b0 ;
       Reg1 <= 'b0 ;
       Reg2 <= 'b0 ;
       Reg3 <= 'b0 ;
       PRDATA <= 'b0 ;
     end
    else if (PENABLE && PSELx && PREADY && PWRITE)
     begin
       case (PADDR[3:2])
         2'b00: begin
                 if (PSTRB[0]==1) Reg0[7:0]   <= PWDATA[7:0]   ; 
                 if (PSTRB[1]==1) Reg0[15:8]  <= PWDATA[15:8]  ;
                 if (PSTRB[2]==1) Reg0[23:16] <= PWDATA[23:16] ;
                 if (PSTRB[3]==1) Reg0[31:24] <= PWDATA[31:24] ;
                end
         2'b01: begin
                  if (PSTRB[0]==1) Reg1[7 :0 ] <= PWDATA[7 :0 ] ; 
                  if (PSTRB[1]==1) Reg1[15:8 ] <= PWDATA[15:8 ] ;
                  if (PSTRB[2]==1) Reg1[23:16] <= PWDATA[23:16] ;
                  if (PSTRB[3]==1) Reg1[31:24] <= PWDATA[31:24] ;
                end
         2'b10: begin
                  if (PSTRB[0]==1) Reg2[7 :0 ] <= PWDATA[7 :0 ] ; 
                  if (PSTRB[1]==1) Reg2[15:8 ] <= PWDATA[15:8 ] ;
                  if (PSTRB[2]==1) Reg2[23:16] <= PWDATA[23:16] ;
                 if (PSTRB[3]==1) Reg2[31:24]  <= PWDATA[31:24] ;
                end
         2'b11: begin
                  if (PSTRB[0]==1) Reg3[7 :0 ] <= PWDATA[7 :0 ] ; 
                  if (PSTRB[1]==1) Reg3[15:8 ] <= PWDATA[15:8 ] ;
                  if (PSTRB[2]==1) Reg3[23:16] <= PWDATA[23:16] ;
                  if (PSTRB[3]==1) Reg3[31:24] <= PWDATA[31:24] ;
                end
       endcase
     end
    else if (PENABLE && PSELx && PREADY && !PWRITE)
     begin
       case (PADDR[3:2])
         2'b00:   PRDATA <= Reg0;
         2'b01:   PRDATA <= Reg1;
         2'b10:   PRDATA <= Reg2;
         2'b11:   PRDATA <= Reg3;
         default: PRDATA <= 'b0;
       endcase
     end
 end


endmodule
