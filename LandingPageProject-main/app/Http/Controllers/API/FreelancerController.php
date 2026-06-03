<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use App\Models\Freelancer;
use App\Models\Project;
use Illuminate\Support\Facades\Schema;
use Illuminate\Http\Request;

class FreelancerController extends Controller
{
    // Get all freelancers
    public function index(Request $request)
    {
        $query = Freelancer::where('status', 'aktif');

        // Filter by keahlian
        if ($request->has('keahlian')) {
            $query->where('keahlian', 'LIKE', '%' . $request->keahlian . '%');
        }

        $freelancers = $query->latest()->paginate(10);

        return response()->json([
            'success' => true,
            'data' => $freelancers
        ]);
    }

    // Get single freelancer
    public function show($id)
    {
        $freelancer = Freelancer::find($id);

        if (!$freelancer) {
            return response()->json([
                'success' => false,
                'message' => 'Freelancer tidak ditemukan'
            ], 404);
        }

        return response()->json([
            'success' => true,
            'data' => $freelancer
        ]);
    }

    // Get reviews for a freelancer (from projects that have review fields)
    public function reviews($id)
    {
        $freelancer = Freelancer::find($id);

        if (!$freelancer) {
            return response()->json([
                'success' => false,
                'message' => 'Freelancer tidak ditemukan'
            ], 404);
        }

        $query = Project::query()
            ->whereHas('offers', function ($query) use ($id) {
                $query->where('freelancer_id', $id)->where('status', 'accepted');
            })
            ->whereNotNull('review_rating')
            ->with(['client'])
            ->latest();

        $reviews = $query->paginate(10);

        $reviews->getCollection()->transform(function ($project) {
            return [
                'project_id' => $project->id,
                'project_title' => $project->judul ?? null,
                'rating' => $project->review_rating,
                'comment' => $project->review_comment,
                'reviewed_at' => $project->reviewed_at,
                'client' => $project->client ? [
                    'id' => $project->client->id,
                    'name' => $project->client->nama_lengkap ?? $project->client->email ?? null,
                ] : null,
            ];
        });

        return response()->json($reviews);
    }

    // Get review history received by authenticated freelancer
    public function myReceivedReviews(Request $request)
    {
        $user = $request->user();
        $freelancer = Freelancer::where('email', $user->email)->first();

        if (!$freelancer) {
            return response()->json([
                'success' => false,
                'message' => 'Freelancer tidak ditemukan'
            ], 404);
        }

        $query = Project::query()
            ->whereHas('offers', function ($query) use ($freelancer) {
                $query->where('freelancer_id', $freelancer->id)->where('status', 'accepted');
            })
            ->whereNotNull('review_rating')
            ->with(['client'])
            ->latest();

        $reviews = $query->paginate(10);

        $reviews->getCollection()->transform(function ($project) {
            return [
                'project_id' => $project->id,
                'project_title' => $project->judul ?? null,
                'rating' => $project->review_rating,
                'comment' => $project->review_comment,
                'reviewed_at' => $project->reviewed_at,
                'client' => $project->client ? [
                    'id' => $project->client->id,
                    'name' => $project->client->nama_lengkap ?? $project->client->email ?? null,
                ] : null,
            ];
        });

        return response()->json([
            'success' => true,
            'data' => $reviews,
        ]);
    }
}
