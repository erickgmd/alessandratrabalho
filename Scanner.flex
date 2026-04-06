%%
%public
%class Scanner
%unicode
%line
%column
%integer
%state COMMENT

%{
    private int commentStartLine = 0;
    private int commentStartColumn = 0;

    private void emit(String tipo, String valor) {
        int linha = yyline + 1;
        int coluna = yycolumn + 1;
        if (valor == null || valor.isEmpty()) {
            System.out.printf("[%d,%d] %s%n", linha, coluna, tipo);
        } else {
            System.out.printf("[%d,%d] %s: %s%n", linha, coluna, tipo, valor);
        }
    }

    private void lexicalError(String mensagem) {
        int linha = yyline + 1;
        int coluna = yycolumn + 1;
        System.out.printf("[%d,%d] erro lexico: %s%n", linha, coluna, mensagem);
    }

    public void scanAll() throws java.io.IOException {
        while (yylex() != YYEOF) {
            // o scanner ja imprime a saida
        }
    }
%}

LETRA           = [A-Za-z]
DIGITO          = [0-9]
ID              = {LETRA}({LETRA}|{DIGITO}|_)*
INT_DEC         = 0|[1-9]{DIGITO}*
FLOAT           = {DIGITO}+"."{DIGITO}+
HEX_DIG         = [0-9a-fA-F]
HEX_INT         = 0x{HEX_DIG}+
WS              = [ \t\r\n\f]+
CHAR_CONST      = \'([^\\'\n\r]|\\[nrt'\\])\'

%%

<YYINITIAL> {
    {WS}                    { /* ignora espacos em branco */ }

    "program"               { emit("palavra reservada", yytext()); return 1; }
    "final"                 { emit("palavra reservada", yytext()); return 1; }
    "class"                 { emit("palavra reservada", yytext()); return 1; }
    "void"                  { emit("palavra reservada", yytext()); return 1; }
    "if"                    { emit("palavra reservada", yytext()); return 1; }
    "else"                  { emit("palavra reservada", yytext()); return 1; }
    "while"                 { emit("palavra reservada", yytext()); return 1; }
    "return"                { emit("palavra reservada", yytext()); return 1; }
    "read"                  { emit("palavra reservada", yytext()); return 1; }
    "print"                 { emit("palavra reservada", yytext()); return 1; }
    "new"                   { emit("palavra reservada", yytext()); return 1; }

    {FLOAT}                 { emit("numero real", yytext()); return 1; }
    {HEX_INT}               { emit("numero hexadecimal", yytext()); return 1; }
    {INT_DEC}               { emit("numero inteiro", yytext()); return 1; }
    {CHAR_CONST}            { emit("constante caractere", yytext()); return 1; }

    {ID}                    { emit("identificador", yytext()); return 1; }

    "=="                    { emit("simbolo", yytext()); return 1; }
    "!="                    { emit("simbolo", yytext()); return 1; }
    ">="                    { emit("simbolo", yytext()); return 1; }
    "<="                    { emit("simbolo", yytext()); return 1; }
    ">"                     { emit("simbolo", yytext()); return 1; }
    "<"                     { emit("simbolo", yytext()); return 1; }
    "="                     { emit("simbolo", yytext()); return 1; }
    "+"                     { emit("simbolo", yytext()); return 1; }
    "-"                     { emit("simbolo", yytext()); return 1; }
    "*"                     { emit("simbolo", yytext()); return 1; }
    "/"                     { emit("simbolo", yytext()); return 1; }
    "%"                     { emit("simbolo", yytext()); return 1; }
    ";"                     { emit("simbolo", yytext()); return 1; }
    ","                     { emit("simbolo", yytext()); return 1; }
    "."                     { emit("simbolo", yytext()); return 1; }
    "("                     { emit("simbolo", yytext()); return 1; }
    ")"                     { emit("simbolo", yytext()); return 1; }
    "{"                     { emit("simbolo", yytext()); return 1; }
    "}"                     { emit("simbolo", yytext()); return 1; }
    "["                     { emit("simbolo", yytext()); return 1; }
    "]"                     { emit("simbolo", yytext()); return 1; }

    "/*"                    {
                                commentStartLine = yyline + 1;
                                commentStartColumn = yycolumn + 1;
                                yybegin(COMMENT);
                             }

    "0X"{HEX_DIG}+          { lexicalError("hexadecimal invalido: use prefixo 0x com x minusculo"); return 1; }
    "0x"                    { lexicalError("hexadecimal invalido: faltou pelo menos um digito hexadecimal apos 0x"); return 1; }
    {DIGITO}+"."            { lexicalError("numero real invalido: ponto isolado ao final"); return 1; }
    "."{DIGITO}+            { lexicalError("numero real invalido: ponto isolado no inicio"); return 1; }
    {DIGITO}+","{DIGITO}+   { lexicalError("numero real invalido: virgula nao e aceita"); return 1; }

    .                       { lexicalError("caractere inesperado: " + yytext()); return 1; }
}

<COMMENT> {
    "/*"                    { lexicalError("comentario aninhado nao e permitido"); }
    "*/"                    { yybegin(YYINITIAL); }
    [^*\n\r/]+              { /* consome conteudo interno */ }
    "*"                     { /* consome * isolado */ }
    "/"                     { /* consome / isolado */ }
    \r\n|\r|\n              { /* mantem contagem de linha/coluna */ }
    <<EOF>>                 {
                                System.out.printf("[%d,%d] erro lexico: comentario de multiplas linhas nao finalizado%n",
                                        commentStartLine, commentStartColumn);
                                return YYEOF;
                             }
}

<<EOF>>                     { return YYEOF; }
