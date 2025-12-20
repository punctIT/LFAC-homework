%{
#include <stdio.h>
#include "parser.tab.h"
#include <string>
%}
%option noyywrap
%%

"PLANT"         { return BGIN; }     
"DEFUSE"        { return END; }      
"SPAWN"         { return MAIN; }
"agent"         { return CLASS; } 
"func"          { return FUNC; }  


"supply"        { return SUPPLY; }

"peek"          { return IF; }    
"fallback"      { return ELSE; } 
"spectate"      { return WHILE; } 
"burst"         { return FOR; }   
"rushB"         { return BREAK; }    
"score"         { return RETURN ; }    
"radio"         { return PRINT; }   
         
"equip"         { return ASSIGN; }      

"ties"          { return EQ; }      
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

"teamwork"      { return AND; }      
"&&"            { return AND; }
"trade"         { return OR; }      
"||"            { return OR; }
"ban"           { return NOT; }      
"!"             { return NOT; }
"->"            { return ARROW; }

"remove"          {return MINUS;}
"add"          {return PLUS;}
"spread"          {return TIMES;}
"split"          {return DIVIDE;}
"kd"          {return MOD;}
"call"         {return CALL;}
 
"cash"  { yylval.Str = new string(yytext); return TYPE; }
"elo"   { yylval.Str = new string(yytext); return TYPE; }
"nametag" { yylval.Str = new string(yytext); return TYPE; }
"flag"   { yylval.Str = new string(yytext); return TYPE; }
"xen"    { yylval.Str = new string(yytext); return TYPE; }


"Alive"  { yylval.Str = new std::string(yytext); return TRUE;}
"Dead"  { yylval.Str = new std::string(yytext); return FALSE;}

"="  {return ASSIGN;}
"equip" {return ASSIGN;}

\"[^\"\n]*\"   { yylval.Str = new std::string(yytext); return STR;}
[a-zA-Z][a-zA-Z0-9]* {yylval.Str = new std::string(yytext); return ID;}

"-"?(0|[1-9][0-9]*)"."[0-9]+ {yylval.Str = new std::string(yytext); return FLOAT_NR;}
"-"?(0|[1-9][0-9]*) {yylval.Str = new std::string(yytext); return INT_NR;}

[ \t] ;
\n {yylineno++;}
. {return yytext[0];}

 
