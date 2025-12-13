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

%token BGIN      
%token END        
%token ASSIGN    
%token NR
%token OPERATORS
%token FUNC     

%token IF      
%token ELSE 
%token WHILE 
%token FOR     
%token BREAK     
%token RETURN     
%token ARROW

%token SUPPLY
%token CLASS      
%token NEW      
%token DELETE       
%token THIS       
%token LOADOUT    
%token EXECUTE      
%token MAIN   
  
%nonassoc EQ NEQ GT LT GTE LTE
%left AND OR
%right NOT


%token TRUE
%token FALSE

%token PRINT;

%token<Str> ID TYPE_NORET TYPE_RET
%start progr
%%
progr :  declarations main {if (errorCount == 0) cout<< "The program is correct!" << endl;}
      ;

declarations : decl           
             |  declarations decl    
             ;

decl       : func_def
           | let
           | class_def
           ;

func_def   : FUNC ID '(' list_param ')' ARROW TYPE_RET start
           | FUNC ID '(' list_param ')' ARROW TYPE_NORET start_void
           ;

start      : BGIN func_body END
           ;

func_body : 
          | func_body let
          | func_body statement
          | func_body return
          ;

statement_body:
              | statement_body statement
              ;

return    : RETURN ID ';'
          | RETURN operatie ';'
          | RETURN ID
          | RETURN operatie
          ;

start_void : BGIN func_body_void END
           ;

func_body_void    : func_body_void let | let
                  | func_body_void statement | statement
                  ;


operatie  : operatie OPERATORS ID OPERATORS ID
          | ID OPERATORS ID
          ;


let  : SUPPLY ID ':' TYPE_RET ';' { 
                              if(!current->existsId($2)) {
                                    current->addVar($4,$2);
                                    delete $4;
                                    delete $2;
                              } else {
                                    errorCount++; 
                                    yyerror("Variable already defined");
                              }
                          }
    |  SUPPLY ID ':' TYPE_RET ASSIGN  ID ';' { 
                              if(!current->existsId($2)) {
                                    current->addVar($4,$2);
                                    delete $4;
                                    delete $2;
                              } else {
                                    errorCount++; 
                                    yyerror("Variable already defined");
                              }
                          }
    |  SUPPLY ID ':' TYPE_NORET ';' { 
                              if(!current->existsId($2)) {
                                    current->addVar($4,$2);
                                    delete $4;
                                    delete $2;
                              } else {
                                    errorCount++; 
                                    yyerror("Variable already defined");
                              }
                          }
     |  SUPPLY ID ':' TYPE_NORET ASSIGN  ID ';' { 
                              if(!current->existsId($2)) {
                                    current->addVar($4,$2);
                                    delete $4;
                                    delete $2;
                              } else {
                                    errorCount++; 
                                    yyerror("Variable already defined");
                              }
                          }
      ;

list_param  : param
            | list_param ','  param 
            ;

            
param : ID ':' TYPE_NORET
      | ID ':' TYPE_RET
      ; 
      

main : FUNC MAIN '(' ')' BGIN statement_body END  
     ;
     
statement: if_statement 
         | while_statement
         | for_statement
         | radio_statment
         | ID ASSIGN ID ';'
         | ID ASSIGN NR ';'
         ;

if_statement: IF '(' predicat ')' BGIN statement_body END else_statement
          ;    
          
else_statement: 
               | ELSE BGIN statement_body END
               ;
while_statement: WHILE '(' predicat ')' BGIN statement_body END

assignment : ID ASSIGN ID 
           | ID ASSIGN NR
           ;

for_statement: FOR '(' assignment ';' predicat ';' assignment ')' BGIN statement_body END
            ;

radio_statment : PRINT '(' ID ')' ';' { /* print */} 
      ;

predicat: ID 
        | '(' predicat ')' 
        | NOT predicat
        | predicat OR predicat
        | predicat AND predicat
        | comparari
        ;  

/*        Clsases         */
class_body: 
          | class_body let
          | class_body func_def
          | class_body statement
          ;
class_def: CLASS ID':' BGIN class_body END;


operatori_comp : EQ | LT | LTE | GT | GTE | NEQ
               ;

comparari : ID operatori_comp ID
          | operatie operatori_comp operatie
          ;

%%

void yyerror(const char * s){
     cout << "error:" << s << " at line: " << yylineno << endl;
}

int main(int argc, char** argv){
     yyin=fopen("tesing.txt","r");
     current = new SymTable("global");
     yyparse();
     cout << "Variables:" <<endl;
     current->printVars();
     delete current;
}