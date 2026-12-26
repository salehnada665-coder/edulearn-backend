<?php
namespace App\Http\Controllers;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use App\Models\User;
class AuthController extends Controller{
public function register(Request $r){
$r->validate(["name"=>"required","email"=>"required|email|unique:users","password"=>"required|min:6"]);
$u=new User();
$u->forceFill(["name"=>$r->name,"email"=>$r->email,
"password"=>Hash::make($r->password),"role"=>$r->role??"student"])->save();
return response()->json(["token"=>$u->createToken("t")->plainTextToken,"user"=>$u]);}
public function login(Request $r){
$u=User::where("email",$r->email)->first();
if(!$u||!Hash::check($r->password,$u->password))
return response()->json(["message"=>"wrong"],401);
return response()->json(["token"=>$u->createToken("t")->plainTextToken,"user"=>$u]);}}
