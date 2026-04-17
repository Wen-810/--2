CHICK   START   0

FIRST   JSUB    INIT_XY     . 設定起點
        JSUB    CH_XY       
        JSUB    NEWFE

MAIN    JSUB    CH_XY       . 1. 確保計算出當前位置
        JSUB    CLRCH       . 2. 擦除舊小雞
        
        JSUB    SHKEY       . 3. 讀取鍵盤
        JSUB    UPDRND      . 4. 更新隨機數
        
        JSUB    CH_XY       . 5. 計算新位置
        JSUB    DRAW        . 6. 畫出新小雞

        JSUB    FE_XY
        JSUB    FDRAW
        
        JSUB    DSCORE      . <--- [新增] 7. 每次迴圈都在左上角畫出分數
        
        J       MAIN        
HALT    J       HALT        

. --- 資料區 ---
NCH_X   WORD    0           
NCH_Y   WORD    0           
CH_X    WORD    35          
CH_Y    WORD    15          
COL_W   WORD    80          
COL_H   WORD    25          
BASE    WORD    X'00B800'   
SCR_PTR WORD    0           

IMG_PTR WORD    0           
ROW_CNT WORD    0           
COL_CNT WORD    0           

ONE     WORD    1           
TWON    WORD    21          . 小雞總寬度
FIVE    WORD    5           . 小雞高度
GAP     WORD    59          . 換行修正 (80 - 21)

KEYB    WORD    X'00C000'   
LEFT    WORD    X'000041'   
RIGHT   WORD    X'000044'   

FE_X    WORD    40
FE_Y    WORD    1
NFE_X   WORD    0
NFE_Y   WORD    0
FE_PTR  WORD    0

RND_MAX WORD    58          
RND_CNT WORD    1           
SPACE   BYTE    C' '        

. === [新增] 分數相關變數 ===
S_TXT   BYTE    C'SCORE: '  . 分數文字標籤 (7個字元)
S_VAL   BYTE    C'0'        . 實際分數數字
TMP_X   WORD    0           . 繪圖暫存 X
TMP_PTR WORD    0           . 繪圖暫存指標
. ===========================

. --- 小雞圖案 (寬度 21) ---
CH_IMG  BYTE    C'         \|/         '
        BYTE    C'       (* ^ *)       '
        BYTE    C'        /   \        '
        BYTE    C'       /     \       '
        BYTE    C'       -------       '

. --- 飼料圖案 ---
FE_IMG  BYTE    C'*'


. --- 子程式 ---
SHKEY   LDX     KEYB      
        LDCH    0,X       
        COMP    #65       
        JEQ     MLIGHT    
        COMP    #68       
        JEQ     MRIGHT    
        J       CLR_K     
 
CLR_K   CLEAR   A         
        LDX     KEYB
        STCH    0,X       
        RSUB


UPDRND  LDA     RND_CNT
        ADD     #17         
        COMP    RND_MAX     
        JGT     RNDRST      
        STA     RND_CNT     
        RSUB

RNDRST  SUB     RND_MAX     
        STA     RND_CNT
        RSUB

INIT_XY LDA     CH_Y
        STA     NCH_Y
        LDA     CH_X
        STA     NCH_X
        RSUB

MLIGHT  LDA     NCH_X
        SUB     #10       
        COMP    #1       
        JLT     LEDGE    
        STA     NCH_X
        J       CLR_K

LEDGE   LDA     #1       
        STA     NCH_X
        J       CLR_K

MRIGHT  LDA     NCH_X
        ADD     #10       
        COMP    #59      
        JGT     REDGE    
        STA     NCH_X
        J       CLR_K

REDGE   LDA     #59      
        STA     NCH_X
        J       CLR_K


CH_XY   LDA     NCH_Y        
        MUL     COL_W        
        ADD     NCH_X        
        ADD     BASE         
        STA     SCR_PTR      
        RSUB

DRAW    LDA     #0
        STA     IMG_PTR      
        STA     ROW_CNT      

ROW_LP  LDA     #0
        STA     COL_CNT      

COL_LP  LDX     IMG_PTR
        LDCH    CH_IMG,X
        LDX     SCR_PTR      
        STCH    0,X          

        LDA     IMG_PTR
        ADD     ONE
        STA     IMG_PTR      
        
        LDA     SCR_PTR
        ADD     ONE
        STA     SCR_PTR      

        LDA     COL_CNT
        ADD     ONE
        STA     COL_CNT
        COMP    TWON         
        JLT     COL_LP       

        LDA     SCR_PTR
        ADD     GAP          
        STA     SCR_PTR
        
        LDA     ROW_CNT
        ADD     ONE
        STA     ROW_CNT
        COMP    FIVE         
        JLT     ROW_LP
        RSUB

CLRCH   LDA     #0
        STA     ROW_CNT      

CROW_LP LDA     #0
        STA     COL_CNT      

CCOL_LP LDX     SCR_PTR      
        LDCH    SPACE        
        STCH    0,X          

        LDA     SCR_PTR
        ADD     ONE
        STA     SCR_PTR      

        LDA     COL_CNT
        ADD     ONE
        STA     COL_CNT
        COMP    TWON         
        JLT     CCOL_LP       

        LDA     SCR_PTR
        ADD     GAP          
        STA     SCR_PTR
        
        LDA     ROW_CNT
        ADD     ONE
        STA     ROW_CNT
        COMP    FIVE         
        JLT     CROW_LP
        RSUB

NEWFE   LDA     #1          
        STA     NFE_Y
        LDA     RND_CNT     
        ADD     #10         
        STA     NFE_X       
        RSUB

FE_XY   LDA     NFE_Y        
        MUL     COL_W        
        ADD     NFE_X        
        ADD     BASE         
        STA     FE_PTR       
        RSUB

FDRAW   . 1. 擦掉舊飼料
        LDX     FE_PTR
        LDCH    SPACE
        STCH    0,X

        . 2. 更新 Y 座標
        LDA     NFE_Y
        ADD     #1
        STA     NFE_Y
        
        . === [關鍵新增] 判斷是否掉到小雞頭頂 ===
        COMP    #15        . 檢查 Y 是否等於 15
        JEQ     CHECK      . 是的話，跳去檢查 X 座標
RET_CHK . =====================================

        COMP    #20         
        JGT     NEWFE       

        . 3. 重新計算位址並畫出
        LDA     NFE_Y
        MUL     COL_W
        ADD     NFE_X
        ADD     BASE
        STA     FE_PTR

        LDX     FE_PTR
        LDCH    FE_IMG
        STCH    0,X
        RSUB

. === [新增] 碰撞判定與加分邏輯 ===
CHECK   LDA     NFE_X
        SUB     NCH_X      . 計算飼料跟小雞的相對距離
        COMP    #6         . 如果距離小於 6 (掉在左翅膀外)
        JLT     RET_CHK    . 沒接到
        COMP    #14        . 如果距離大於 14 (掉在右翅膀外)
        JGT     RET_CHK    . 沒接到
        
        . --- 成功接到！加分 ---
        CLEAR   A
        LDCH    S_VAL      . 讀取目前分數
        ADD     #1         . 加 1
        COMP    #58        . ASCII 的 ':' (9 的下一個)
        JEQ     RST_S      . 如果超過 9，跳去歸零
        STCH    S_VAL      . 存回新分數
        J       NEWFE      . 直接重生新飼料
        
RST_S   LDA     #48        . ASCII 的 '0'
        STCH    S_VAL
        J       NEWFE
. =====================================

. === [新增] 繪製分數板 ===
DSCORE  LDA     #0
        STA     TMP_X
DS_LP   LDX     TMP_X
        LDCH    S_TXT,X    . 讀取 'SCORE: ' 的字元
        LDA     BASE       . 螢幕左上角
        ADD     TMP_X
        STA     TMP_PTR
        LDX     TMP_PTR
        STCH    0,X        . 畫到螢幕上
        
        LDA     TMP_X
        ADD     ONE
        STA     TMP_X
        COMP    #7         . 檢查 7 個字元畫完沒
        JLT     DS_LP
        
        . 畫出數字
        LDA     BASE
        ADD     #7         . 緊接在文字後面
        STA     TMP_PTR
        LDX     TMP_PTR
        CLEAR   A
        LDCH    S_VAL      . 讀取目前分數數字
        STCH    0,X        . 畫到螢幕上
        RSUB
. =====================================

RMAIN   RSUB

        END     FIRST