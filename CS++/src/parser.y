
%code requires {
  #include <string>
  using namespace std;
}

%{
#include <iostream>
#include "SymTable.h"
extern FILE* yyin;
extern char* yytext;
extern int yylineno;
extern int yylex();
void yyerror(const char * s);
class SymTable* current;
int errorCount = 0;
%}

%union {
     std::string* Str;
}

//%destructor { delete $$; } <Str> 

%token BGIN      
%token END        
%token ASSIGN    
%token NR
%token FUNC     

%token PEEK       
%token FALLBACK   
%token SPECTATE 
%token BURST     
%token RUSHB     
%token SCORE     
%token ARROW

%token AGENT      
%token BUY       
%token SELL       
%token ME        
%token LOADOUT    
%token EXECUTE      
%token SPAWN   
  
%token EQ
%token NEQ
%token GT
%token LT
%token GTE
%token LTE

%token AND
%token OR
%token NOT

%token TRUE
%token FALSE

%token RADIO;

%token<Str> ID TYPE
%start progr
%%
progr :  declarations main {if (errorCount == 0) cout<< "The program is correct!" << endl;}
      ;

declarations : decl           
	      |  declarations decl    
	      ;

decl       :  TYPE ID ';' { 
                              if(!current->existsId($2)) {
                                    current->addVar($1,$2);
                                    delete $1;
                                    delete $2;
                              } else {
                                   errorCount++; 
                                   yyerror("Variable already defined");
                              }
                          }
              | func_def
           ;

func_def   : FUNC ID '(' list_param ')' ARROW TYPE start

start      : BGIN func_body END
           ;

func_body  : TYPE ID ';'
           | func_body TYPE ID ';'
           ;

list_param : param
            | list_param ','  param 
            ;
            
param : TYPE ID 
      ; 
      

main : BGIN list END  
     ;
     

list :  statement ';' 
     | list statement ';'
     ;

statement: ID ASSIGN ID
         | ID ASSIGN NR  		 
         | ID '(' call_list ')'
         ;
        
call_list : NR
           | call_list ',' NR
           ;
%%

void yyerror(const char * s){
     cout << "error:" << s << " at line: " << yylineno << endl;
}

int main(int argc, char** argv){
     yyin=fopen(argv[1],"r");
     current = new SymTable("global");
     yyparse();
     cout << "Variables:" <<endl;
     current->printVars();
     delete current;
} 