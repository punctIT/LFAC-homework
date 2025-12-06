%{
#include <stdio.h>
#include "parser.tab.h"
#include <string>
%}
%option noyywrap
%%

"PLANT"         { return BGIN; }     
"DEFUSE"        { return END; }      
"SPAWN"         { return SPAWN; }
"Agent"         { return AGENT; } 
"LOADOUT"       { return LOADOUT;}
"EXECUTE"       { return EXECUTE;}
"func"          { return FUNC; }  


"Peek"          { return PEEK; }    
"Fallback"      { return FALLBACK; } 
"Spectate"      { return SPECTATE; } 
"Burst"         { return BURST; }   
"rushB"         { return RUSHB; }    
"Score"         { return SCORE; }    
"Radio"         { return RADIO; }   

"Buy"           { return BUY; }      
"sell"          { return SELL; }     
"me"            { return ME; }       
"Equip"         { return ASSIGN; }      

"Ties"          { return EQ; }      
"=="            { return EQ; }      
"noob"          { return NEQ; }     
"!="            { return NEQ; }

"win"           { return GT; }      
">"             { return GT; }
"lose"          { return LT; }      
"<"             { return LT; }

"win_eq"        { return GTE; }     
">="            { return GTE; }
"lose_eq"       { return LTE; }      
"<="            { return LTE; }

"Teamwork"      { return AND; }      
"&&"            { return AND; }
"trade"         { return OR; }      
"||"            { return OR; }
"ban"           { return NOT; }      
"!"             { return NOT; }
"->"            { return ARROW; }

"cash"  { yylval.Str = new string(yytext); return TYPE; }
"elo"   { yylval.Str = new string(yytext); return TYPE; }
"nametag" { yylval.Str = new string(yytext); return TYPE; }
"flag"   { yylval.Str = new string(yytext); return TYPE; }
"xen"    { yylval.Str = new string(yytext); return TYPE; }


"Alive"  { return TRUE; }
"Dead"  { return FALSE; }

[a-zA-Z][a-zA-Z0-9]* {yylval.Str = new std::string(yytext); return ID;}
":=" {return ASSIGN;}
[0-9]+ {return NR;}
[ \t] ;
\n {yylineno++;}
. {return yytext[0];}

 
