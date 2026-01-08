%code requires {
  #include <string>
  #include <vector>

  using namespace std;
}

%{
#include <iostream>
#include <fstream>
#include "SymTable.h"
#include "AST.h"
#include "DataInfo.h"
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
FuncInfo* currentFunc = nullptr;
%}

%union {
     std::string* Str;
     struct ASTNode* Expr;
     std::vector<struct ASTNode*>* InstructionList;
     std::vector<std::string>* StringList;
}

%token BGIN      
%token END        
%token ASSIGN    
%token FUNC     
%token CALL

%token IF      
%token ELSE 
%token WHILE     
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
%type <Expr> expr call_func_expr class_call method_class_call statement  return let
%type <Str> func_header  param 
%type <InstructionList> main_body statement_body func_body list_param_without_type main start
%type <StringList> list_param 
%type <Expr> main_types_allowed if_statement while_statement assignment radio_statment else_statement call_func
%start progr 
%%

/*
     Craciun Fericit!
     Toate comentariile is scrie in prima zi de CRACIUN 
     Ora exacta , ca la radio romaina actualitai : 11.40 PM (doar nu is nebum sa ma trezessc la ora aia dimineata)
     Sper sa nu fie greselei , de asemenea IS SCRIE DOAR PENTRU A TINE MINE ca , pana se prezinta acest proiect mai e 
     mult timp SI de asemnea multe alte proiecte (spre exemplu cel la retele de 7000 de lini de cod)

     Sarbatori Fericite 
                                                                                Semntat cu stima si respect
                                                                                     Mos Craciun
     11:42 PM | 25:12:2025 
*/
progr : main { 
            if (errorCount == 0 && $1 != nullptr) {
                cout << "The program is correct! Starting execution..." << endl;
                cout << "--- Executing Main Block ---" << endl;
                //un fel de ,,constructor" pt clase ,(deoarce nu avem explicit new)
                for (SymTable* table : tables) {
                    if (!table->classInitInstructions.empty()) {
                        for (ASTNode* node : table->classInitInstructions) {
                            if (node != nullptr) node->evaluate();
                        }
                    }
                }
                //TINE MINE $1 e stiva programului  de tipu 
                //INSTUCTUONLIST (ADICA un vecctor ded AST - uri)
                for (ASTNode* node : *$1) {
                    // toate instructiuniile bagate in maain se evalueaza
                    //la run time , nu la parsare
                    if (node != nullptr) node->evaluate();
                }
            }
         }
      | declarations main {
            if (errorCount == 0 && $2 != nullptr) {
                cout << "The program is correct! Starting execution..." << endl;
                cout << "--- Executing Main Block ---" << endl;
                for (SymTable* table : tables) {
                    //un fel de ,,constructor" pt clase ,(deoarce nu avem explicit new)
                    //practic , verifica pt tabel daca are clase, , ceea ce va merge oricum doar pt primu
                    //cel global , deoarece in restu nu se pot declara clase 
                    if (!table->classInitInstructions.empty()) {
                        for (ASTNode* node : table->classInitInstructions) {
                            if (node != nullptr) node->evaluate();
                        }
                    }
                }
                //TINE MINE $1 e stiva programului  de tipu 
                //INSTUCTUONLIST (ADICA un vecctor ded AST - uri)
                for (ASTNode* node : *$2) {
                    // toate instructiuniile bagate in maain se evalueaza
                    //la run time , nu la parsare
                    if (node != nullptr) node->evaluate();
                }
            }
         }
      ;

declarations :  decl           
             |  declarations decl    
             ;

decl       : func_def
           | let
           | class_def
           | assignment
           ;



//pt fiecare stanement se face o lista de AST uri 
//adica variabiile care sunt in acel statement ,
// si pt fiecare statement se baga in lista de AST
statement_body: { $$ = new vector<ASTNode*>(); }
              | statement_body statement {
                  if($2 != nullptr) $1->push_back($2);
                  $$ = $1;
              }
              ;
//iar, pt main , se face o lista de AST uri , care urmeaza sa fie rurate
main_body: { $$ = new vector<ASTNode*>(); }
         | main_body main_types_allowed {
            if($2 != nullptr) $1->push_back($2);
            $$ = $1;
         }
         ;
//lista permisa in MAIN ( fara declarari de clase/fucntii)
main_types_allowed: assignment { $$ = $1; } // dupa cum se vede mai sus , se adauga in lista cu AST uri , ast ul per tip
                  | radio_statment { $$ = $1; }//analog
                  | call_func  { $$ = $1; }//analog
                  | if_statement {$$ = $1;}
                  | while_statement{$$=$1;}
                  | return { $$ = nullptr; }//...
                  ;

// let, *ideea din rust
// forma supply NUME:TYPE ; (cu sau fara asignnare)
let  : SUPPLY ID ':' TYPE ';' { 
            //se adauga in Symtableul actual , *adica in fucntie/clasa specifica
            //se verifica erorile , adica daca a mai fost definit inainte(nu se perminit redefirini)
            //ca AST retuntat va si nullprt deoarce nu are valoare , aceasta urmnad sa fie o val default
            auto error = current->addVar($4, $2, Value::NEW(*$4, ""));
            if(!error.empty()){ errorCount++; yyerror(error.c_str()); } 
            $$ = nullptr; 
       }
     | SUPPLY ID ':' TYPE ASSIGN expr ';' { 
            //aici e un pic mai interesant ce sa zic
            //la fel , inati se verficia ca mai sus daca e redeclrata etc etc
            //dar partea intereseanta aici vine , verifica daca nu cumva se afla intr o CLASA
            //daca se afla intr o CLASA se adauga la AST ul instructiiunilor claselor (FIECARE CLASA ARE O LISTA DE ASTURI)
            auto error = current->addVar($4, $2, Value::NEW(*$4, ""));
            if(!error.empty()){ yyerror(error.c_str()); errorCount++; }
            if (*$4 != $6->type) {
                string err = "Error: Cannot initialize variable '" + *$2 + 
                             "' of type " + *$4 + " with value of type " + $6->type;
                yyerror(err.c_str());
                errorCount++;
            }
            ASTNode* initAsgn = new AssignmentNode(*$2, $6, current);
            // ATENTIE <DE VERIRICAT> (parerea mea? ceva ciudat cu currentfFunc)
            if (currentFunc != nullptr) {
                $$ = initAsgn; 
            } else if (current->name.find("Class_") == 0) {
                current->classInitInstructions.push_back(initAsgn);
                $$ = nullptr; 
            } else {
                $$ = initAsgn;
            }
            
       }
     | SUPPLY ID ':' ID ';' { 
            // Aici chestiile sunt banale , pe scurt , de doare undeva de AST , e null , deoarce e clasa , iar asta se face 
            //evaloarea ca un fel de constructor , adica mai sus ,  si partic se fac doar verificarile BASIC
            //sa nu fie redefinita 
            auto exists = current->check_class($4);
            if(!exists.first.empty()){ errorCount++; yyerror(exists.first.c_str()); } 
            auto error = current->addVar($4, $2, Value::NEW(*$4, ""));
            if(!error.empty()){ errorCount++; yyerror(error.c_str()); } 
            $$ = nullptr;
       }
     ;
// lista cu parametru FOLOSITA LA DECLARAREA de functii. aici e sub formaa name:TYPE
list_param : param { 
               $$ = new vector<string>(); 
               $$->push_back(*$1);
             }
           | list_param ',' param { 
               $1->push_back(*$3); 
               $$ = $1; 
             }
           ;

param : ID ':' TYPE {
            //ASTA e temp, adica pt fiecare functiie se adauga paametrii in astea temp, ca ulterior sa fie salvati in Symtabel, 
            // nume si type pentru a pute fi verificati ulterior
            tempParamTypes.push_back(*$3);
            tempParamNames.push_back(*$1);
            //aici in Symtabelul functiei noi declarate se adauga variabilele , ADICA are sens ,
            // nu vrei dupa sa le redeclarezi CORECT?? 
            current->addVar($3, $1, Value::NEW(*$3, ""));
            
            $$ = $3; 
      }
      ;
 
      

main : FUNC MAIN '(' ')' BGIN main_body END   {
            currentFunc = nullptr; 
            $$ = $6;
     }
     ;
     
statement: if_statement     { $$ = $1; }
         | while_statement  { $$ = $1; }
         | assignment       { $$ = $1; }
         | radio_statment   { $$ = $1; }
         | call_func        { $$ = $1; }
         | return           { $$ = $1; }
         | BREAK ';'        { $$ = nullptr; } // breaku e inutil , nu l am mai implelementa ca nu cerea in cetinta
         ;

if_statement: IF '(' expr ')' BGIN statement_body END else_statement
          { $$ = nullptr; } // cum e specificat in enunt , AST ul statmenturilor diferite de PRINT si ASIGNARE , in rest NULL
          ;    
          
else_statement: { $$ = nullptr; } // cum e specificat in enunt , AST ul statmenturilor diferite de PRINT si ASIGNARE , in rest NULL
               | ELSE BGIN statement_body END
               { $$ = nullptr; } // cum e specificat in enunt , AST ul statmenturilor diferite de PRINT si ASIGNARE , in rest NULL
               ;
while_statement: WHILE '(' expr ')' BGIN statement_body END
               { $$ = nullptr; }// cum e specificat in enunt , AST ul statmenturilor diferite de PRINT si ASIGNARE , in rest NULL
               ;



radio_statment : PRINT '(' expr ')' ';' { 
                                             $$ = new PrintNode($3); // cum ziceam mai sus , e specificat ,se face un nou "SPECIAL" pt el 
                                        } 
      ;


list_param_without_type:  { $$ = new std::vector<ASTNode*>(); } // apel fara parametrii ,LISTA GOALA
    | expr { 
        $$ = new std::vector<ASTNode*>();  // apel cu parametrii se adauga in lista de AST uri , expresiile 
        $$->push_back($1); // se adauga ast ul in lista
    }
    | list_param_without_type ',' expr { 
        $1->push_back($3);  // analog ca mai sus
        $$ = $1; 
    }
    ;




/*        Clase         */
class_body: 
          | class_body let // definirea de varibalile
          | class_body func_def //definirea de clse
          ;
class_def: CLASS ID {
                // aici se creaza o doua clasa , se verifica 
                // standard , sa nu se redefineasca , etc etc
                auto error =  current->addClass($2);
                if(!error.empty()) {
                   yyerror(error.c_str());
                   errorCount+=1;
                }
                // aici e partea inresenataa, se creeaza un nou tabel , SYMTABLE, care in are ca parinte 
                // pe tabelu curent(ADICA CEL GLOBAl)
                string scopeName = "Class_" + *$2;
                current = new SymTable(scopeName.c_str(), current);
                tables.push_back(current); // se adauga in lista globala cu tabele
            } ':' BGIN class_body END{
                current = current->getParent(); // cand se termina cu functia se reintoarece la cel global
            };
// apelu de varabile din clase
class_call: ID '.' ID {
     // se verifica caa varibabila sa fie deinita , si sa fie clasa
     // de asemenea se verficai si campu sa existe in clasa respectiva
     auto data = current->check_class_var($1, $3, tables);
     if (!data.first.empty()) {
          yyerror(data.first.c_str());
           errorCount+=1;
     }

     auto objectInfo = current->check_var($1); 
     string className = objectInfo.second.type;// se ia tipu varabilei
     
     // se creeaa nodu , cu valoare clasei ,
     $$ = new ClassFieldNode(*$1, *$3, className, data.second.type);
}
// apelu de metode in clase
method_class_call: ID'.'ID'('list_param_without_type')'{
     // analog ca mai sus se fac apelarile BASIC , sa fie  , sa existe , sa aiba campurile
     //pratic , ce e normal
     auto data = current-> check_class_func($1,$3,tables);
     if(data.first.empty()==false){
          yyerror(data.first.c_str());
           errorCount+=1;
     }
     // aici se fac verificariile pt parametrii dati functiei
     // adica , daca sunt de tipul corespunzator , etc etc 
     // daca is numarul care trbuie , SA NU fie mai multi mai putini 
     // tot ce trebuie 

     std::vector<std::string> types;
     for(auto node : *$5) types.push_back(node->type);

     auto error = current->call_method_check($1, $3, types, tables);
     if(!error.empty()){
          yyerror(error.c_str());
           errorCount+=1;
     }
     // Si iar ca mai sus
     // se face un Nod AST pt Method Call
     $$ = new ClassMethodCallNode(*$1, *$3, data.second.returnType, *$5, current);
     tempParamTypes.clear();
     // de asemenea la final , nu mai avem nevoide de parametii temporali , asa ca se sterg
}

/*        Expresii  (aici se atunca laptopu pe geam)      */

expr : ID {
          //chestie BASCI , numele unei variaabile, se verifica , aaca exista
          // daca da , ii face un ID node , cu tipe , si tabelu in care e
          auto res = current->check_var($1); 
          if (!res.first.empty()) {
               yyerror(res.first.c_str());
                errorCount+=1;
          }
          //valoarea e luata la evaluate , cu funct lookup
          $$ = new IdNode(*$1, res.second.type, current);
     }
     | INT_NR { $$ = new IntNode{*$1}; } // basic , int 
     | FLOAT_NR {$$ = new FloatNode{*$1}; }//basic float nod
     | STR { $$ = new StrNode{*$1}; } // ananlog
     | TRUE { $$ = new BoolNode{*$1}; } // ..
     | FALSE { $$ = new BoolNode{*$1};  } // ..
     | class_call { $$ = $1; }  // aici se propaga , explic cand ajung la clasa
     | method_class_call { $$ = $1; } // analog 
     | call_func_expr { $$ = $1; } //analig
     | expr AND expr  {
          // veriricari basic de tip
          //adia sa fie acelasi tip , de variabila 
          // cum e in cetinta , nu si permisa castari(sau castane , cum dracu s a traduce in romana )
          auto val = ASTNode::check_type($1,$3);
          if(!val.empty()){
               yyerror(val.c_str());
               errorCount+=1;
          }
          // se creeaza un nod AST de tip binar(funtia evaluate se ocupa de tot)
          $$ =new BinaryNode("&&",$1,$3,$1->type);
     }     
     | expr OR expr   {
          // veriricari basic de tip
          //adia sa fie acelasi tip , de variabila 
          // cum e in cetinta , nu si permisa castari(sau castane , cum dracu s a traduce in romana )
          auto val = ASTNode::check_type($1,$3);
          if(!val.empty()){
               yyerror(val.c_str());
               errorCount+=1;
          }

          $$ =new BinaryNode("||",$1,$3,$1->type);
     }        
     | NOT expr      {$$ = new UnaryNode("not", $2, $2->type);} 
     | expr EQ expr  {
          // veriricari basic de tip
          //adia sa fie acelasi tip , de variabila 
          // cum e in cetinta , nu si permisa castari(sau castane , cum dracu s a traduce in romana )
          auto val = ASTNode::check_type($1,$3);
          if(!val.empty()){
               yyerror(val.c_str());
               errorCount+=1;
          }
          $$ =new BinaryNode("==",$1,$3,$1->type);
     }    
     | expr NEQ expr  {
          // veriricari basic de tip
          //adia sa fie acelasi tip , de variabila 
          // cum e in cetinta , nu si permisa castari(sau castane , cum dracu s a traduce in romana )
          auto val = ASTNode::check_type($1,$3);
          if(!val.empty()){
               yyerror(val.c_str());
               errorCount+=1;
          }

          $$ =new BinaryNode("!=",$1,$3,$1->type);
     }
     | expr LT expr  {
          // .. analog ca mai sus
          auto val = ASTNode::check_type($1,$3);
          if(!val.empty()){
               yyerror(val.c_str());
               errorCount+=1;
          }
          $$ =new BinaryNode("<",$1,$3,$1->type);
     }
     | expr LTE expr {
          // ... 
          auto val = ASTNode::check_type($1,$3);
          if(!val.empty()){
               yyerror(val.c_str());
               errorCount+=1;
          }
          $$ =new BinaryNode("<=",$1,$3,$1->type);
     }
     | expr GT expr  {
          // ... 
          auto val = ASTNode::check_type($1,$3);
          if(!val.empty()){
               yyerror(val.c_str());
               errorCount+=1;
          }
          $$ =new BinaryNode(">",$1,$3,$1->type);
     }
     | expr GTE expr  {
          // ... 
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

/*        Functii (alta parte unde s a aruncat laptopu pe geam * era si frig afara saracu de el )        */
call_func :  CALL ID '(' list_param_without_type ')' ';' {
     // iar ca mai sus , deja m am saturat
     // BASIC , daca exista
     auto data = current->check_fun($2);
     if(!data.first. empty()){
          yyerror(data.first.c_str());
          errorCount+=1;
     }

     std::vector<std::string> types;
     for(auto node : *$4) types.push_back(node->type); // se adauga typeurile care trebuie verificata

      // aici se verficca typurile , sa fie numarul 
      // SA FIE ce tipuri trrebuie etc etc
     auto error = current->call_func($2, types);
     if(!error.empty()) { yyerror(error.c_str()); errorCount++; }
     // si cum v am obisnuit dragi citiori , nodu AST
     $$ = new CallNode(*$2, *$4, current);
}

// call in expresii , 
/*
 ceva = ceva(nimic) add 1;
*/
call_func_expr : ID '(' list_param_without_type ')' {
     // analog ca mai sus , verificatile basic
     // tip , nume etc
     auto data = current->check_fun($1);
     if(!data.first.empty()){
          yyerror(data.first.c_str());
          errorCount++;
     }
     //basic ca mai sus , verificati de ty
     std::vector<std::string> types;
     for(auto node : *$3) types.push_back(node->type);
     //basic ca mai sus
     auto error = current->call_func($1, types);
     if(!error.empty()){
          yyerror(error.c_str());
          errorCount++;
     }
     //analog
     ASTNode* node = new CallNode(*$1, *$3, current);
     node->type = data.second.returnType;  // aici ii da la tip , tipul de se retunreaza ,
     $$ = node;
}

// aici se declara functii noi doar deageru
func_header : FUNC ID {
                //verificari initilae, nume etc
                // faza "smechera" , din cauza strucntuii nume(PARAETRII)->TYPE
                // trebuie facut un post update la tip 
                // de aceea momentan e trecut pe pending 
                auto error =  current->addFunct(new string("pending"), $2,{});
                if(!error.empty()) {
                   yyerror(error.c_str());
                }
                //smecherie , se creeaza tabelu symtable ,
                string scopeName = "Function_" + *$2;
                current = new SymTable(scopeName.c_str(), current);
                tables.push_back(current);// analog ca mai sus
                // aici , infomratiile despre functiia in care se afla parseru la momentu actual
                currentFunc = &current->getParent()->ids_fun[*$2]; 
                //momentan nu se stie daca are return , umreaza sa fie updatat in caz afirmativ
                //adica daca se gaseste return , si da , se fac verificarile
                currentFunc->has_return = false;
                $$ = $2;
            }
//aici e functia in sine HEADER + BODY
func_def   : func_header '(' list_param ')' ARROW TYPE{
                //cum am detaliat mai sus postUPdateul
                current->getParent()->updateFuncType($1, $6, tempParamTypes, tempParamNames);
               }
               start{
                    current->getParent()->ids_fun[*$1].body = *$8;
                    current = current->getParent();
                    // da clear cand se iese din bodyul functiei ca nu mai are sens
                    tempParamTypes.clear(); 
                    tempParamNames.clear();
                    // aici se ferifica daca are return , 
                    // sa fie ce trebuie , sa fie , sa aiba paramtetii care trebuie
                    auto error = current->has_return(currentFunc);
                    if(!error.empty()){
                         yyerror(error.c_str());
                         errorCount+=1;
                    }
                    //practic s a iesit din funtie , nu mai e intr o fucntie anume
                    currentFunc = nullptr;

                };
            //functie de tip XEN(VOID)
            // nu mai detaliez , analog ca mai sus
           | func_header '(' ')' ARROW TYPE
            { 
                current->getParent()->updateFuncType($1, $5, tempParamTypes, tempParamNames);
            }
            start{
                current->getParent()->ids_fun[*$1].body = *$7;
                
                current = current->getParent();
                tempParamTypes.clear();
                tempParamNames.clear();
                //cout<<currentFunc->name<<endl;
                auto error = current->has_return(currentFunc);
                if(!error.empty()){
                    yyerror(error.c_str());
                    errorCount+=1;
                    }
                currentFunc = nullptr;

            }
           ;

// start , e folosit in genral pt functii
start : BGIN func_body END { $$ = $2; } ;
           ;


//ce contine functia in sine , ce e permis , 
// declarari si statements
func_body : { $$ = new vector<ASTNode*>(); } // vector care , adica lista pt ast uri
          | func_body let { 
                if ($2 != nullptr) $1->push_back($2);//se adauga frumos fiecare statement
                $$ = $1; 
          }
          | func_body statement {
                if ($2 != nullptr) $1->push_back($2); // analog ca mai sus
                $$ = $1;
          }
          ;
//vedeta zilei , functia de return , , iar se ferifica ce trebuie
// sa fie celasti tip , 
return    : RETURN expr ';' { 
                              auto val = ASTNode::check_retType(currentFunc,$2);
                              if(!val.empty()){
                              yyerror(val.c_str());
                              errorCount+=1;
                              }
                              //cout<<"functia "<<currentFunc->name<<" are return!"<<endl;
                              currentFunc->has_return = true;
                              $$ = new ReturnNode($2, $2->type);
                              // se creeaza un nod de return (cacatu asta a fost complicat)
                         }
                          ;


/*        Asignare        */


// si ultima , dar nu cea din urma 
// asignarea
assignment : ID ASSIGN expr ';' {
               //verificaa tot ce trebuie , sa existe varbialia
               // sa fie acelasi tip;
               auto data = current->check_var($1);
               if(!data.first.empty()){
                    yyerror(data.first.c_str());
               }
               if(data.second.type !=$3->type){
                    std::string err = "Error " ;
                    err+=data.second.type;
                    err+=" and ";
                    err+= ($3->type)+" not the same type";
                    yyerror( err.c_str());
                    errorCount+=1;
               }
               //daca e ok ,din punct de vedere a Symtable , se creeaza
               // AST ul de asigments
               $$ = new AssignmentNode(*$1, $3, current);
           }
           //asta e folista pt clase , e aceasi chestie  , cad se fac modifica la campu unei clase
           | ID '.' ID ASSIGN expr ';' 
           {
               //verificariile necesare
               auto data = current->check_class_var($1, $3, tables);
               if (!data.first.empty()) {
                    yyerror(data.first.c_str());
                    errorCount+=1;
               }
               if(data.second.type != $5->type) {
                    string err = "Error: Class field of type " + data.second.type + " assigned with " + $5->type;
                    yyerror(err.c_str());
                    errorCount++;
               }
               $$ = new ClassAssignmentNode(*$1, *$3, $5, current);
           }
           | method_class_call ';'
           ;

%%

void yyerror(const char * s){
     cout << "error:" << s << " at line: " << yylineno << endl;
}

int main(int argc, char** argv){
     yyin=fopen("input_corect.cs++","r");
     current = new SymTable("global");
     tables.push_back(current);
     yyparse();


     ofstream out("tables.txt"); 
     for(int i = 0; i < tables.size(); ++i) {
          out << "=== Table: " << tables[i]->name << " ===" << endl;
          tables[i]->printToFile(out); 
          out << endl;
     }
     out.close();
     delete current;
     
}