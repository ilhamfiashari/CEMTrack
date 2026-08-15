<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Question;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class QuestionController extends Controller
{
    function index()
    {
        return [
            'success' => true,
            'message' => 'Sukses mengambil data',
            'data' => Question::orderBy('position', 'ASC')->get()
        ];    
    }

    function store(Request $request)
    {
        $request->validate([
            'title' => 'required',
            'description' => 'required'
        ]);

        $question = Question::create([
            'title' => $request->title,
            'description' => $request->description,
            'position' => $request->position
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Success save question',
            'data' => $question
        ]);
    }

    function editPosition(Request $request)
    {
           $request->validate([
            'positions' => 'required|array'
        ]);

        DB::transaction(function () use ($request) {
          foreach ($request->positions as $index => $id) {
                Question::where('id', $id)->update([
                    'position' => $index + 1
                ]);
            }  
        });

        return response()->json([
            'success' => true,
            'message' => 'Success update question',
        ]); 
    }
    
    function editQuestion(Request $request)
    {
        $request->validate([
            'id' => 'required',
            'title' => 'required',
            'description' => 'required'
        ]);

        Question::find($request->id)->update([
            'title' => $request->title,
            'description' => $request->description
        ]);
        
        return response()->json([
            'success' => true,
            'message' => 'Success update question',
        ]); 
    }
   
    function deleteQuestion(Request $request)
    {
        $request->validate([
            'id' => 'required'
        ]);

        Question::find($request->id)->delete();
        
        return response()->json([
            'success' => true,
            'message' => 'Success delete question',
        ]); 
    }
}
