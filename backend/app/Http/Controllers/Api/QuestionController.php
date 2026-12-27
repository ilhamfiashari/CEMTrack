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
            'title' => 'required|string|max:255',
            'description' => 'required|string|max:5000',
            'position' => 'nullable|integer|min:0|max:100000',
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
            'positions' => 'required|array|max:1000',
            'positions.*' => 'required|integer|distinct',
        ]);

        DB::transaction(function () use ($request) {
          foreach (array_values($request->positions) as $index => $id) {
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
            'id' => 'required|integer',
            'title' => 'required|string|max:255',
            'description' => 'required|string|max:5000',
        ]);

        $question = Question::find($request->id);

        if (! $question) {
            return response()->json([
                'success' => false,
                'message' => 'Pertanyaan tidak ditemukan.'
            ], 404);
        }

        $question->update([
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
            'id' => 'required|integer',
        ]);

        $question = Question::find($request->id);

        if (! $question) {
            return response()->json([
                'success' => false,
                'message' => 'Pertanyaan tidak ditemukan.'
            ], 404);
        }

        $question->delete();

        return response()->json([
            'success' => true,
            'message' => 'Success delete question',
        ]);
    }
}
