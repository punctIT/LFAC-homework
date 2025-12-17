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
%token INT_NR
%token FLOAT_NR
%token FUNC     
%token CALL

%token IF      
%token ELSE 
%token WHILE 
%token FOR     
%token BREAK     
%token RETURN     
%token ARROW

%token STR

%token SUPPLY
%token CLASS      
%token NEW      
%token DELETE       
%token THIS           
%token MAIN   


%token PLUS
%token MINUS
%token DIVIDE
%token TIMES
%token MOD

%left OR
%left AND
%nonassoc EQ NEQ GT LT GTE LTE
%left PLUS MINUS DIVIDE TIMES MOD 
%right NOT

%token TRUE
%token FALSE

%token PRINT

%token<Str> ID TYPE_NORET TYPE_RET
%start progr
%%
progr :  declarations main {if (errorCount == 0) cout<< "The program is correct!" << endl;}
      ;

declarations :  decl           
             |  declarations decl    
             ;

decl       : func_def
           | let
           | class_def
           | assignment
           ;



statement_body:
              | statement_body statement
              ;

main_body: 
         | main_body main_types_allowed
         ;
main_types_allowed: if_statement 
                  | while_statement
                  | call_func
                  | for_statement
                  | radio_statment
                  | assignment
                  | method_class_call
                  | return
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
    |  SUPPLY ID ':' TYPE_RET ASSIGN  INT_NR ';' { 
                              if(!current->existsId($2)) {
                                    current->addVar($4,$2);
                                    delete $4;
                                    delete $2;
                              } else {
                                    errorCount++; 
                                    yyerror("Variable already defined");
                              }
                          }


    |  SUPPLY ID ':' TYPE_RET ASSIGN  FLOAT_NR ';' { 
                              if(!current->existsId($2)) {
                                    current->addVar($4,$2);
                                    delete $4;
                                    delete $2;
                              } else {
                                    errorCount++; 
                                    yyerror("Variable already defined");
                              }
                          }


      |  SUPPLY ID ':' TYPE_RET ASSIGN  STR ';' { 
                              if(!current->existsId($2)) {
                                    current->addVar($4,$2);
                                    delete $4;
                                    delete $2;
                              } else {
                                    errorCount++; 
                                    yyerror("Variable already defined");
                              }
                          }

      |  SUPPLY ID ':' TYPE_RET ASSIGN  TRUE ';' { 
                              if(!current->existsId($2)) {
                                    current->addVar($4,$2);
                                    delete $4;
                                    delete $2;
                              } else {
                                    errorCount++; 
                                    yyerror("Variable already defined");
                              }
                          }

      |  SUPPLY ID ':' TYPE_RET ASSIGN  FALSE ';' { 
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
      

main : FUNC MAIN '(' ')' BGIN main_body END  
     ;
     
statement: if_statement 
         | while_statement
         | call_func
         | for_statement
         | radio_statment
         | assignment
         | method_class_call
         | BREAK ';'
         | return
         ;

if_statement: IF '(' expr ')' BGIN statement_body END else_statement
          ;    
          
else_statement: 
               | ELSE BGIN statement_body END
               ;
while_statement: WHILE '(' expr ')' BGIN statement_body END



for_statement: FOR '(' ID ASSIGN expr ';' expr ';' ID ASSIGN expr ')' BGIN statement_body END
            ;

radio_statment : PRINT '(' expr ')' ';' { /* print */} 
      ;


list_param_without_type:  expr
                        | list_param_without_type ','  expr
                        |
                        ;




/*        Classes         */
class_body: 
          | class_body let
          | class_body func_def
          ;
class_def: CLASS ID':' BGIN class_body END;
class_call: ID'.'ID 
method_class_call: ID'.'ID'('list_param_without_type')' ';'

/*        Expresii        */

expr : ID
     | INT_NR
     | FLOAT_NR
     | STR
     | TRUE
     | FALSE 
     | call_func_expr
     | expr AND expr          
     | expr OR expr          
     | NOT expr            
     | expr EQ expr       
     | expr NEQ expr
     | expr LT expr
     | expr LTE expr
     | expr GT expr
     | expr GTE expr
     | '(' expr ')'  
     | expr PLUS expr
     | expr MINUS expr
     | expr DIVIDE expr
     | expr TIMES expr
     | expr MOD expr   
     | NEW ID '(' list_param_without_type ')'  
     ;

/*        Functii        */

call_func : CALL ID '(' list_param_without_type ')' ';'

call_func_expr : ID '(' list_param_without_type ')'

func_def   : FUNC ID '(' list_param ')' ARROW TYPE_RET start
           | FUNC ID '(' list_param ')' ARROW TYPE_NORET start_void
           | FUNC ID '(' ')' ARROW TYPE_NORET start_void
           | FUNC ID '(' ')' ARROW TYPE_RET start
           ;

start      : BGIN func_body END
           ;

func_body : 
          | func_body let
          | func_body statement
          ;

return    : RETURN expr ';'
          ;

start_void : BGIN func_body_void END
           ;

func_body_void : /* empty */
               | func_body_void let
               | func_body_void statement
               ;

/*        Asignare        */



assignment : ID ASSIGN expr ';'
           | class_call ASSIGN expr ';'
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