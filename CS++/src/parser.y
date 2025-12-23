%code requires {
  #include <string>
  #include <vector>

  using namespace std;
}

%{
#include <iostream>
#include "SymTable.h"
#include "AST.h"
extern FILE* yyin;
extern char* yytext;
extern int yylineno;
extern int yylex();
void yyerror(const char * s);
class SymTable* current;
int errorCount = 0;
vector<string> tempParamTypes;
vector<string> tempParamNames;
vector<SymTable*> tables;
%}

%union {
     std::string* Str;
     struct ASTNode* Expr;
}

%token BGIN      
%token END        
%token ASSIGN    
%token FUNC     
%token CALL

%token IF      
%token ELSE 
%token WHILE 
%token FOR     
%token BREAK     
%token RETURN     
%token ARROW

%token SUPPLY
%token CLASS            
%token MAIN   


%token PLUS
%token MINUS
%token DIVIDE
%token TIMES
%token MOD

%left OR
%left AND
%nonassoc EQ NEQ GT LT GTE LTE
%left PLUS MINUS
%left DIVIDE TIMES MOD 
%right NOT


%token PRINT

%token<Str> ID FLOAT_NR INT_NR TYPE STR TRUE FALSE 
%type <Expr> expr call_func_expr class_call method_class_call
%type <Str> func_header
%start progr
%%
progr : main
      | declarations main {if (errorCount == 0) cout<< "The program is correct!" << endl;}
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
                  | return
                  ;



let  : SUPPLY ID ':' TYPE ';' { 
                              auto error = current->addVar($4, $2, Value::NEW(*$4, ""));
                              if(!error.empty()){
                                   errorCount++; 
                                   yyerror(error.c_str());
                              } 
                         }
    |  SUPPLY ID ':' TYPE ASSIGN  expr ';' { 
                              Value val = $6->evaluate(); 
                              auto error = current->addVar($4, $2, val);
                              
                              if(!error.empty()){
                                   errorCount++; 
                                   yyerror(error.c_str());
                              }
                          }
     | SUPPLY ID ':' ID ';' { 
                              auto exists = current->check_class($4);
                              if(!exists.empty()){
                                 errorCount++; 
                                 yyerror(exists.c_str());
                              } 
                              auto error = current->addVar($4,$2,Value::NEW(*$4,""));
                              if(!error.empty()){
                                 errorCount++; 
                                 yyerror(error.c_str());
                              } 
                          }
      ;

list_param  : param
            | list_param ','  param 
            ;


param : ID ':' TYPE{
            tempParamTypes.push_back(*$3);
            tempParamNames.push_back(*$1);
            current->addVar($3, $1,Value::NEW(*$3,""));
      }
      ; 
      

main : FUNC MAIN '(' ')' BGIN main_body END  
     ;
     
statement: if_statement 
         | while_statement
         | call_func
         | for_statement
         | radio_statment
         | assignment
         | BREAK ';'
         | return
         ;

if_statement: IF '(' expr ')' BGIN statement_body END else_statement
          ;    
          
else_statement: 
               | ELSE BGIN statement_body END
               ;
while_statement: WHILE '(' expr ')' BGIN statement_body END
               ;



for_statement: FOR '(' ID ASSIGN expr ';' expr ';' ID ASSIGN expr ')' BGIN statement_body END
            ;

radio_statment : PRINT '(' expr ')' ';' { auto printeaza = $3->evaluate();
                                             printeaza.print();
                                             cout<<endl;
                                        } 
      ;


list_param_without_type:  expr {tempParamTypes.push_back($1->type);}
                        | list_param_without_type ','  expr {tempParamTypes.push_back($3->type);}
                        |
                        ;




/*        Clase         */
class_body: 
          | class_body let
          | class_body func_def
          ;
class_def: CLASS ID {
                auto error =  current->addClass($2);
                if(!error.empty()) {
                   yyerror(error.c_str());
                }
                string scopeName = "Class_" + *$2;
                current = new SymTable(scopeName.c_str(), current);
                tables.push_back(current);
            } ':' BGIN class_body END{
                current->printVars();
                current->printFunc();
                current = current->getParent();
            };
class_call: ID'.'ID {
     auto data = current-> check_class_var($1,$3,tables);
     if(data.first.empty()==false){
          yyerror(data.first.c_str());
     }
     //TO DO < IN FUCNTIE DE TYPE SA DEA < TYPE SI VAL
     $$ =new IdNode("CLASA", data.second);
}
method_class_call: ID'.'ID'('list_param_without_type')'{
     auto data = current-> check_class_func($1,$3,tables);
     if(data.first.empty()==false){
          yyerror(data.first.c_str());
     }

     auto error = current->call_func($1, tempParamTypes);
     if(!error.empty()){
          yyerror(error.c_str());
     }
     tempParamTypes.clear();
      //TO DO < IN FUCNTIE DE TYPE SA DEA < TYPE SI VAL
     $$ =new IdNode("CLASA", data.second);
}

/*        Expresii        */

expr : ID {
          auto type = current->check_var($1);
          //std::cout<<type<<std::endl;
          if(!type.first.empty()){
              errorCount+=1;
              yyerror(type.first.c_str()); 
          }
          //TO DO , LUAT VALOARE 
          $$ =new IdNode("Value", type.second);
     }
     | INT_NR { $$ = new IntNode{*$1}; }
     | FLOAT_NR {$$ = new FloatNode{*$1}; }
     | STR { $$ = new StrNode{*$1}; }
     | TRUE { $$ = new BoolNode{*$1}; }
     | FALSE { $$ = new BoolNode{*$1};  }
     | class_call { $$ = $1; } 
     | method_class_call { $$ = $1; } 
     | call_func_expr { $$ = $1; } 
     | expr AND expr  {
          auto val = ASTNode::check_type($1,$3);
          if(!val.empty()){
               yyerror(val.c_str());
               errorCount+=1;
          }
          $$ =new BinaryNode("&&",$1,$3,$1->type);
     }     
     | expr OR expr   {
          auto val = ASTNode::check_type($1,$3);
          if(!val.empty()){
               yyerror(val.c_str());
               errorCount+=1;
          }

          $$ =new BinaryNode("||",$1,$3,$1->type);
     }        
     | NOT expr      {$$ = new IdNode($2->text, $2->type);}  
     | expr EQ expr  {
          auto val = ASTNode::check_type($1,$3);
          if(!val.empty()){
               yyerror(val.c_str());
               errorCount+=1;
          }
          $$ =new BinaryNode("==",$1,$3,$1->type);
     }    
     | expr NEQ expr  {
          auto val = ASTNode::check_type($1,$3);
          if(!val.empty()){
               yyerror(val.c_str());
               errorCount+=1;
          }

          $$ =new BinaryNode("!=",$1,$3,$1->type);
     }
     | expr LT expr  {
          auto val = ASTNode::check_type($1,$3);
          if(!val.empty()){
               yyerror(val.c_str());
               errorCount+=1;
          }
          $$ =new BinaryNode("<",$1,$3,$1->type);
     }
     | expr LTE expr {
          auto val = ASTNode::check_type($1,$3);
          if(!val.empty()){
               yyerror(val.c_str());
               errorCount+=1;
          }
          $$ =new BinaryNode("<=",$1,$3,$1->type);
     }
     | expr GT expr  {
          auto val = ASTNode::check_type($1,$3);
          if(!val.empty()){
               yyerror(val.c_str());
               errorCount+=1;
          }
          $$ =new BinaryNode(">",$1,$3,$1->type);
     }
     | expr GTE expr  {
          auto val = ASTNode::check_type($1,$3);
          if(!val.empty()){
               yyerror(val.c_str());
               errorCount+=1;
          }
         $$ =new BinaryNode(">=",$1,$3,$1->type);
     }
     | '(' expr ')'   {$$ = $2;}
     | expr PLUS expr  {
          auto val = ASTNode::check_type($1,$3);
          if(!val.empty()){
               yyerror(val.c_str());
               errorCount+=1;
          }
          $$ =new BinaryNode("+",$1,$3,$1->type);
     }
     | expr MINUS expr  {
          auto val = ASTNode::check_type($1,$3);
          if(!val.empty()){
               yyerror(val.c_str());
               errorCount+=1;
          }
          $$ =new BinaryNode("-",$1,$3,$1->type);
     }
     | expr DIVIDE expr  {
          auto val = ASTNode::check_type($1,$3);
          if(!val.empty()){
               yyerror(val.c_str());
               errorCount+=1;
          }
          $$ =new BinaryNode("/",$1,$3,$1->type);
     }
     | expr TIMES expr  {
          auto val = ASTNode::check_type($1,$3);
          if(!val.empty()){
               yyerror(val.c_str());
               errorCount+=1;
          }
          $$ =new BinaryNode("*",$1,$3,$1->type);
     }
     | expr MOD expr    {
          auto val = ASTNode::check_type($1,$3);
          if(!val.empty()){
               yyerror(val.c_str());
               errorCount+=1;
          }
          $$ =new BinaryNode("%",$1,$3,$1->type);
     }
     ;

/*        Functii        */

call_func : CALL ID '(' list_param_without_type ')' ';' {
     auto data = current->check_fun($2);
     if(!data.first.empty()){
          yyerror(data.first.c_str());
     }

     auto error = current->call_func($2, tempParamTypes);
     if(!error.empty()){
          yyerror(error.c_str());
     }
     tempParamTypes.clear();
}

call_func_expr : ID '(' list_param_without_type ')'{
     auto data = current->check_fun($1);
     if(!data.first.empty()){
          yyerror(data.first.c_str());
     }



     auto error = current->call_func($1, tempParamTypes);
     if(!error.empty()){
          yyerror(error.c_str());
     }
     tempParamTypes.clear();
     $$ =new IdNode("Value", data.second);
}

func_header : FUNC ID {
                auto error =  current->addFunct(new string("pending"), $2,{});
                if(!error.empty()) {
                   yyerror(error.c_str());
                }
                string scopeName = "Function_" + *$2;
                
                current = new SymTable(scopeName.c_str(), current);
                tables.push_back(current);
                $$ = $2;
            }

func_def   : func_header '(' list_param ')' ARROW TYPE start{
                current->getParent()->updateFuncType($1, $6, tempParamTypes, tempParamNames);
                current->printVars();
                current = current->getParent();
                tempParamTypes.clear();
                tempParamNames.clear();
            }
           | func_header '(' ')' ARROW TYPE start
            { 
                current->getParent()->updateFuncType($1, $5, tempParamTypes, tempParamNames);
                current->printVars();
                current = current->getParent();
                tempParamTypes.clear();
                tempParamNames.clear();
            }
           ;

start      : BGIN func_body END
           ;

func_body : 
          | func_body let
          | func_body statement
          ;

return    : RETURN expr ';'
          ;


/*        Asignare        */



assignment : ID ASSIGN expr ';' {
               auto data = current->check_var($1);
               if(!data.first.empty()){
                    yyerror(data.first.c_str());
               }
               if(data.second !=$3->type){
                    std::string err = "Error " ;
                    err+=data.second;
                    err+=" and ";
                    err+= ($3->type)+" not the same type";
                    yyerror( err.c_str());
                    errorCount+=1;
               }
           }
           | class_call ASSIGN expr ';'
           {
               if($1->type != $3->type) {
                    string err = "Error: Class field of type " + $1->type + " assigned with " + $3->type;
                    yyerror(err.c_str());
                    errorCount++;
               }
           }
           | method_class_call ';'
           ;

%%

void yyerror(const char * s){
     cout << "error:" << s << " at line: " << yylineno << endl;
}

int main(int argc, char** argv){
     yyin=fopen("tesing.cs++","r");
     current = new SymTable("global");
     tables.push_back(current);
     yyparse();
     
     current->printVars();

     
     current->printFunc();

   
     current->printClass();
     for(int i=0;i<tables.size();++i){
          for (auto const& [name, info] : tables[i]->ids_var) {
               cout << "  -> " << name << " (" << info.type << ") = ";
               info.val.print();
               cout << endl;
          }
     }
     delete current;
     
}